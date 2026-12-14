#!/usr/bin/env bash
# 优雅停止本地 SGLang 服务：端口定位 → SIGINT → SIGTERM → SIGKILL → 验证
# 用法: ./scripts/stop-sglang.sh [端口]     默认端口 30000
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${1:-30000}"
PID_FILE="${PID_FILE:-$REPO_ROOT/sglang.pid}"

# 找出监听该端口的进程 PID（仅匹配 LISTEN 状态，避免误杀客户端连接）
pids_on_port() {
  if command -v lsof >/dev/null 2>&1; then
    lsof -ti "tcp:${PORT}" -sTCP:LISTEN 2>/dev/null || true
  else
    pgrep -f "sglang.launch_server.*--port[ =]${PORT}" 2>/dev/null || true
  fi
}

# 收集给定 PID 列表及其直接子进程（macOS multiprocessing spawn 出的 scheduler/detokenizer 子进程）
collect_process_tree() {
  local parent_pids="$1" p children
  for p in $parent_pids; do
    echo "$p"
    if command -v pgrep >/dev/null 2>&1; then
      children="$(pgrep -P "$p" 2>/dev/null || true)"
      if [[ -n "$children" ]]; then
        echo "$children"
      fi
    fi
  done | sort -u
}

# 检查一组 PID 中是否还有存活进程（使用 bash 内建 kill -0，不依赖外部 ps 权限）
alive_in_list() {
  local p
  for p in $1; do
    if kill -0 "$p" 2>/dev/null; then
      echo "$p"
    fi
  done
}

# 等待端口释放且记录的进程树全部退出，最多 seconds 秒
wait_until_gone() {
  local seconds="$1" tracked="$2" port_list alive_list
  for _ in $(seq 1 "$seconds"); do
    port_list="$(pids_on_port)"
    alive_list="$(alive_in_list "$tracked")"
    if [[ -z "$port_list" && -z "$alive_list" ]]; then
      return 0
    fi
    sleep 1
  done
  return 1
}

PIDS="$(pids_on_port)"
# 如果端口未查到，但存在 PID_FILE 且进程仍存活，也纳入管理
if [[ -z "$PIDS" && -f "$PID_FILE" ]]; then
   recorded_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [[ -n "$recorded_pid" ]] && kill -0 "$recorded_pid" 2>/dev/null; then
    PIDS="$recorded_pid"
  else
    rm -f "$PID_FILE"
  fi
fi

if [[ -z "$PIDS" ]]; then
  echo "端口 ${PORT} 上没有正在监听的进程，服务可能已经停止。"
  exit 0
fi

# 关键：在向父进程发信号前，先记录子进程树（防止父进程先退出后子进程变为 launchd 孤儿进程）
TRACKED_PIDS="$(collect_process_tree "$PIDS")"
echo "找到占用端口 ${PORT} 的进程: $(echo "$PIDS" | tr '\n' ' ')"
if [[ "$TRACKED_PIDS" != "$PIDS" ]]; then
  echo "关联进程树 (含 scheduler/worker 子进程): $(echo "$TRACKED_PIDS" | tr '\n' ' ')"
fi

# 1) SIGINT：优雅退出，让服务完成在途请求并释放内存
echo "→ 发送 SIGINT，等待优雅退出（最多 10 秒）..."
for pid in $PIDS; do kill -INT "$pid" 2>/dev/null || true; done
if wait_until_gone 10 "$TRACKED_PIDS"; then
  echo "✓ 服务已优雅停止。"
else
  # 2) SIGTERM：对仍在监听端口或残留在进程树中的进程发送 SIGTERM
  echo "→ 仍在运行，发送 SIGTERM（最多 5 秒）..."
  REMAINING="$( { pids_on_port; alive_in_list "$TRACKED_PIDS"; } | sort -u )"
  for pid in $REMAINING; do kill -TERM "$pid" 2>/dev/null || true; done
  if wait_until_gone 5 "$TRACKED_PIDS"; then
    echo "✓ 服务已停止。"
  else
    # 3) SIGKILL：最后手段
    echo "→ 强制发送 SIGKILL..."
    REMAINING="$( { pids_on_port; alive_in_list "$TRACKED_PIDS"; } | sort -u )"
    for pid in $REMAINING; do kill -9 "$pid" 2>/dev/null || true; done
    if wait_until_gone 3 "$TRACKED_PIDS"; then
      echo "✓ 服务已强制停止。"
    else
      echo "✗ 端口 ${PORT} 仍被占用，请手动检查: lsof -i tcp:${PORT}" >&2
      exit 1
    fi
  fi
fi

# 清理 PID 文件
rm -f "$PID_FILE"

# 验证：端口应已释放
STILL="$(pids_on_port)"
if [[ -n "$STILL" ]]; then
  echo "✗ 仍有进程占用端口 ${PORT}: $(echo "$STILL" | tr '\n' ' ')" >&2
  exit 1
fi
echo "✓ 验证通过：端口 ${PORT} 已释放。"

# 检查可能残留的 scheduler / engine 子进程（社区已知的 Ctrl+C 残留问题）
STILL_TREE="$(alive_in_list "$TRACKED_PIDS")"
LEFT="$(pgrep -fl 'sglang.launch_server|sglang::scheduler' 2>/dev/null || true)"
if [[ -n "$STILL_TREE" || -n "$LEFT" ]]; then
  echo "⚠ 检测到可能残留的 SGLang 进程（会继续占内存），请确认后处理:" >&2
  [[ -n "$STILL_TREE" ]] && echo "  未退出子进程 PID: $(echo "$STILL_TREE" | tr '\n' ' ')" >&2
  [[ -n "$LEFT" ]] && echo "$LEFT" >&2
  echo "  如需强制结束: pkill -f 'sglang.launch_server'" >&2
else
  echo "✓ 无残留 SGLang 进程。"
fi
