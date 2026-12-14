#!/usr/bin/env bash
# 在 Apple Silicon Mac 上用 MLX 后端启动 SGLang 服务
# 用法: ./scripts/start-sglang-mac.sh [模型ID或路径]
set -euo pipefail

MODEL="${1:-Qwen/Qwen3-0.6B}"
PORT="${PORT:-30000}"

# 国内下载模型加速（如已下好可注释掉）
export HF_ENDPOINT="${HF_ENDPOINT:-https://hf-mirror.com}"

# 请按实际情况修改：SGLang 源码目录与其虚拟环境
SGLANG_DIR="${SGLANG_DIR:-$HOME/repo/sglang-metal}"
VENV="${VENV:-$SGLANG_DIR/sglang-metal/bin/activate}"

if [[ ! -f "$VENV" ]]; then
  echo "未找到虚拟环境: $VENV" >&2
  echo "请设置 VENV 环境变量指向 sglang-metal/bin/activate" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$VENV"
cd "$SGLANG_DIR"

echo "启动模型: $MODEL  |  端口: $PORT"

exec env SGLANG_USE_MLX=1 python -m sglang.launch_server \
  --model-path "$MODEL" \
  --disable-decode-cuda-graph \
  --disable-prefill-cuda-graph \
  --host 0.0.0.0 \
  --port "$PORT"
