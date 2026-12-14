#!/usr/bin/env bash
# 在 Apple Silicon Mac 上用 MLX 后端启动 SGLang 服务
# 用法:
#   ./scripts/start-sglang-mac.sh [模型ID或路径]           # 前台运行（默认，Ctrl+C 停止）
#   ./scripts/start-sglang-mac.sh [模型ID或路径] --daemon  # 后台运行（写入 sglang.pid / sglang.log 并等待就绪）
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

DAEMON=0
MODEL_ARG=""

usage() {
  cat <<'EOF'
用法: ./scripts/start-sglang-mac.sh [选项] [模型ID或路径]

选项:
  -d, --daemon    后台运行服务，记录 sglang.pid 与 sglang.log，并等待 /health 就绪
  -h, --help      显示此帮助信息

环境变量:
  MODEL           模型 ID 或本地路径（默认: Qwen/Qwen3-0.6B）
  HOST            监听地址（默认: 0.0.0.0）
  PORT            监听端口（默认: 30000）
  SGLANG_DIR      SGLang 源码目录（默认自动探测 ~/repo/sglang-metal 或 ~/repo/sglang）
  VENV            虚拟环境 activate 路径（默认: $SGLANG_DIR/sglang-metal/bin/activate）
  HF_ENDPOINT     HuggingFace 镜像地址（默认: https://hf-mirror.com）
EOF
}

for arg in "$@"; do
  case "$arg" in
    -d|--daemon)
      DAEMON=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "未知选项: $arg" >&2
      usage >&2
      exit 1
      ;;
    *)
      MODEL_ARG="$arg"
      ;;
  esac
done

MODEL="${MODEL_ARG:-${MODEL:-Qwen/Qwen3-0.6B}}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-30000}"
PID_FILE="${PID_FILE:-$REPO_ROOT/sglang.pid}"
LOG_FILE="${LOG_FILE:-$REPO_ROOT/sglang.log}"

# 国内下载模型加速（如已下好可注释掉）
export HF_ENDPOINT="${HF_ENDPOINT:-https://hf-mirror.com}"

# 自动探测 SGLang 源码目录与虚拟环境
if [[ -z "${SGLANG_DIR:-}" ]]; then
  if [[ -d "$HOME/repo/sglang-metal" ]]; then
    SGLANG_DIR="$HOME/repo/sglang-metal"
  elif [[ -d "$HOME/repo/sglang" ]]; then
    SGLANG_DIR="$HOME/repo/sglang"
  else
    SGLANG_DIR="$HOME/repo/sglang-metal"
  fi
fi

if [[ -z "${VENV:-}" ]]; then
  if [[ -f "$SGLANG_DIR/sglang-metal/bin/activate" ]]; then
    VENV="$SGLANG_DIR/sglang-metal/bin/activate"
  elif [[ -f "$SGLANG_DIR/.venv/bin/activate" ]]; then
    VENV="$SGLANG_DIR/.venv/bin/activate"
  else
    VENV="$SGLANG_DIR/sglang-metal/bin/activate"
  fi
fi

if [[ ! -f "$VENV" ]]; then
  echo "✗ 未找到虚拟环境: $VENV" >&2
  echo "  请检查 SGLANG_DIR ($SGLANG_DIR) 或设置 VENV 环境变量指向 activate 脚本。" >&2
  exit 1
fi

# 启动前预检：端口是否已被占用
if command -v lsof >/dev/null 2>&1; then
  EXISTING_PID="$(lsof -ti "tcp:${PORT}" -sTCP:LISTEN 2>/dev/null || true)"
  if [[ -n "$EXISTING_PID" ]]; then
    echo "✗ 端口 ${PORT} 已被占用 (PID: $(echo "$EXISTING_PID" | tr '\n' ' '))" >&2
    echo "  如需直接测试: ./scripts/ask.sh" >&2
    echo "  如需重启服务: ./scripts/stop-sglang.sh ${PORT} && ./scripts/start-sglang-mac.sh" >&2
    exit 1
  fi
fi

# shellcheck disable=SC1090
source "$VENV"
cd "$SGLANG_DIR"

CMD=(
  env SGLANG_USE_MLX=1 python -m sglang.launch_server
  --model-path "$MODEL"
  --disable-decode-cuda-graph
  --disable-prefill-cuda-graph
  --host "$HOST"
  --port "$PORT"
)

echo "模型: $MODEL  |  监听: ${HOST}:${PORT}  |  源码目录: $SGLANG_DIR"

if [[ "$DAEMON" -eq 1 ]]; then
  nohup "${CMD[@]}" >"$LOG_FILE" 2>&1 &
  SERVER_PID=$!
  echo "$SERVER_PID" >"$PID_FILE"
  echo "→ 后台进程已启动 (PID: $SERVER_PID)"
  echo "  PID 文件: $PID_FILE"
  echo "  日志文件: $LOG_FILE"
  echo -n "→ 等待服务就绪 (/health) "

  MAX_WAIT="${MAX_WAIT:-90}"
  for _ in $(seq 1 "$MAX_WAIT"); do
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
      echo ""
      echo "✗ 服务进程 (PID: $SERVER_PID) 已异常退出，最近日志如下:" >&2
      tail -n 25 "$LOG_FILE" >&2 || true
      rm -f "$PID_FILE"
      exit 1
    fi
    if curl -sf --max-time 2 "http://127.0.0.1:${PORT}/health" >/dev/null 2>&1; then
      echo ""
      echo "✓ 服务已就绪！可执行 ./scripts/ask.sh 测试，或用 ./scripts/stop-sglang.sh ${PORT} 停止。"
      exit 0
    fi
    echo -n "."
    sleep 1
  done

  echo ""
  echo "⚠ 等待 ${MAX_WAIT}s 仍未就绪（首次下载模型或加载较慢时可能发生），请查看日志: tail -f $LOG_FILE"
  exit 0
else
  echo "→ 前台模式运行中（按 Ctrl+C 停止；如需后台运行请加 --daemon）"
  exec "${CMD[@]}"
fi
