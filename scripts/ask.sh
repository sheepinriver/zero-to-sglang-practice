#!/usr/bin/env bash
# 向本地 SGLang 服务发送一个 Chat Completions 请求
# 用法: ./scripts/ask.sh "你的问题"
set -euo pipefail

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-30000}"
MODEL="${MODEL:-Qwen/Qwen3-0.6B}"
QUESTION="${1:-用一句话介绍你自己}"

# 用 python 生成合法 JSON，避免问题里的引号破坏结构
PAYLOAD=$(python3 -c '
import json, sys
print(json.dumps({
    "model": sys.argv[1],
    "messages": [{"role": "user", "content": sys.argv[2]}]
}, ensure_ascii=False))
' "$MODEL" "$QUESTION")

curl -s "http://${HOST}:${PORT}/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD"
echo
