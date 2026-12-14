#!/usr/bin/env bash
# 优雅停止本地 SGLang 服务：端口定位 → SIGINT → SIGTERM → SIGKILL → 验证
# 用法: ./scripts/stop-sglang.sh [端口]     默认端口 30000
set -uo pipefail

PORT="${1:-30000}"

# 找出占用端口的 PID（macOS / Linux 通用）；lsof 不在时回退到 pgrep
pids_on_port() {
  if command -v lsof >/dev/null 2>&1; then
    lsof -ti "tcp:${PORT}" 2>/dev/null || true
  else
    pgrep -f "sglang.launch_server.*--port[ =]${PORT}" 2>/dev/null || true
  fi
}

# 等待进程退出，最多 seconds 秒；全部退出返回 0
wait_until_gone() {
  local seconds="$1" p list
  for _ in $(seq 1 "$seconds"); do
    list="$(pids_on_port)"
    if [[ -z "$list" ]]; then
      return 0
    fi
    sleep 1
  done
  return 1
}

PIDS="$(pids_on_port)"
if [[ -z "$PIDS" ]]; then
  echo "端口 ${PORT} 上没有正在监听的进程，服务可能已经停止。"
  exit 0
fi

echo "找到占用端口 ${PORT} 的进程: $(echo "$PIDS" | tr '\n' ' ')"

# 1) SIGINT：优雅退出，让服务完成在途请求并释放内存
echo "→ 发送 SIGINT，等待优雅退出（最多 10 秒）..."
for pid in $PIDS; do kill -INT "$pid" 2>/dev/null || true; done
if wait_until_gone 10; then
  echo "✓ 服务已优雅停止。"
else
  # 2) SIGTERM
  echo "→ 仍在运行，发送 SIGTERM（最多 5 秒）..."
  for pid in $(pids_on_port); do kill -TERM "$pid" 2>/dev/null || true; done
  if wait_until_gone 5; then
    echo "✓ 服务已停止。"
  else
    # 3) SIGKILL：最后手段
    echo "→ 强制发送 SIGKILL（可能留下残留进程）..."
    for pid in $(pids_on_port); do kill -9 "$pid" 2>/dev/null || true; done
    if wait_until_gone 3; then
      echo "✓ 服务已强制停止。"
    else
      echo "✗ 端口 ${PORT} 仍被占用，请手动检查: lsof -i tcp:${PORT}" >&2
      exit 1
    fi
  fi
fi

# 验证：端口应已释放
STILL="$(pids_on_port)"
if [[ -n "$STILL" ]]; then
  echo "✗ 仍有进程占用端口 ${PORT}: $(echo "$STILL" | tr '\n' ' ')" >&2
  exit 1
fi
echo "✓ 验证通过：端口 ${PORT} 已释放。"

# 检查可能残留的 scheduler / engine 子进程（社区已知的 Ctrl+C 残留问题）
LEFT="$(pgrep -fl 'sglang.launch_server|sglang::scheduler' 2>/dev/null || true)"
if [[ -n "$LEFT" ]]; then
  echo "⚠ 检测到可能残留的 SGLang 进程（会继续占内存），请确认后处理:" >&2
  echo "$LEFT" >&2
  echo "  如需强制结束: pkill -f 'sglang.launch_server'" >&2
else
  echo "✓ 无残留 SGLang 进程。"
fi
