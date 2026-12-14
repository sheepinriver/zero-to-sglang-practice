#!/usr/bin/env bash
# 向本地 SGLang 服务发送一个 Chat Completions 请求
# 用法:
#   ./scripts/ask.sh "你的问题"
#   ./scripts/ask.sh --stream "你的问题"
#   ./scripts/ask.sh --raw "你的问题"
set -euo pipefail

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-30000}"
MODEL="${MODEL:-Qwen/Qwen3-0.6B}"
RAW=0
STREAM=0
QUESTION=""

usage() {
  cat <<'EOF'
用法: ./scripts/ask.sh [选项] [问题]

选项:
  --stream            使用流式输出 (SSE) 实时打印生成内容
  --raw               直接输出服务端返回的原始 JSON
  -m, --model MODEL   指定模型名称（默认: Qwen/Qwen3-0.6B）
  -h, --help          显示此帮助信息

环境变量:
  HOST                服务地址（默认: 127.0.0.1）
  PORT                服务端口（默认: 30000）
  MODEL               模型名称（默认: Qwen/Qwen3-0.6B）
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --raw)
      RAW=1
      shift
      ;;
    --stream)
      STREAM=1
      shift
      ;;
    -m|--model)
      MODEL="${2:?--model 需要参数}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "未知选项: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      QUESTION="$1"
      shift
      ;;
  esac
done

QUESTION="${QUESTION:-用一句话介绍你自己}"
BASE_URL="http://${HOST}:${PORT}"

# 1) 健康检查：确认服务可达
if ! curl -sf --max-time 2 "${BASE_URL}/health" >/dev/null 2>&1; then
  echo "✗ 无法连接到 SGLang 服务 (${BASE_URL})。" >&2
  echo "  请先启动服务: ./scripts/start-sglang-mac.sh" >&2
  exit 1
fi

# 用 python 生成合法 JSON，避免问题里的引号破坏结构
PAYLOAD=$(python3 -c '
import json, sys
print(json.dumps({
    "model": sys.argv[1],
    "messages": [{"role": "user", "content": sys.argv[2]}],
    "stream": sys.argv[3] == "1"
}, ensure_ascii=False))
' "$MODEL" "$QUESTION" "$STREAM")

if [[ "$STREAM" -eq 1 ]]; then
  curl -sN "${BASE_URL}/v1/chat/completions" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD" | python3 -c '
import json, sys, time
t0 = time.monotonic()
first_token_t = None
tokens = 0
for line in sys.stdin:
    line = line.strip()
    if not line.startswith("data: "):
        continue
    data = line[6:]
    if data == "[DONE]":
        break
    try:
        chunk = json.loads(data)
        delta = chunk.get("choices", [{}])[0].get("delta", {})
        piece = delta.get("reasoning_content") or delta.get("content") or ""
        if piece:
            if first_token_t is None:
                first_token_t = time.monotonic()
            tokens += 1
            sys.stdout.write(piece)
            sys.stdout.flush()
    except Exception:
        pass
elapsed = time.monotonic() - t0
ttft = (first_token_t - t0) if first_token_t else elapsed
print(f"\n\n--- [stream] TTFT: {ttft:.2f}s | 总耗时: {elapsed:.2f}s | chunks: {tokens} ---")
'
  exit 0
fi

START_MS=$(python3 -c 'import time; print(int(time.time() * 1000))')
RESPONSE=$(curl -sf "${BASE_URL}/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")
END_MS=$(python3 -c 'import time; print(int(time.time() * 1000))')
ELAPSED_MS=$((END_MS - START_MS))

if [[ "$RAW" -eq 1 ]]; then
  echo "$RESPONSE"
  exit 0
fi

python3 -c '
import json, sys
resp = json.loads(sys.argv[1])
elapsed_s = int(sys.argv[2]) / 1000.0
choice = resp.get("choices", [{}])[0]
msg = choice.get("message", {})
reasoning = (msg.get("reasoning_content") or "").strip()
content = (msg.get("content") or "").strip()
usage = resp.get("usage", {})
p_tok = usage.get("prompt_tokens", 0)
c_tok = usage.get("completion_tokens", 0)
tps = (c_tok / elapsed_s) if elapsed_s > 0 and c_tok else 0.0

if reasoning:
    print(f"[思考]\n{reasoning}\n")
print(content)
print(f"\n--- 模型: {resp.get(\"model\", \"\")} | prompt: {p_tok} tok | completion: {c_tok} tok | 耗时: {elapsed_s:.2f}s ({tps:.1f} tok/s) ---")
' "$RESPONSE" "$ELAPSED_MS"
