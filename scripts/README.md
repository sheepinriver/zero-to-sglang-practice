# 运维与测试脚本

围绕本地 M1 Mac（MLX 后端）SGLang 服务的完整生命周期脚本：启动 → 请求验证 → 优雅停止。

## 脚本速查

| 脚本 | 用途 | 常用命令 |
| --- | --- | --- |
| [start-sglang-mac.sh](start-sglang-mac.sh) | 启动 SGLang 服务（支持前台 / 后台模式与端口预检） | `./scripts/start-sglang-mac.sh`<br>`./scripts/start-sglang-mac.sh --daemon` |
| [ask.sh](ask.sh) | 发送 Chat Completions 测试请求，统计耗时与 tok/s | `./scripts/ask.sh "你的问题"`<br>`./scripts/ask.sh --stream "你的问题"`<br>`./scripts/ask.sh --raw` |
| [stop-sglang.sh](stop-sglang.sh) | 按 `SIGINT → SIGTERM → SIGKILL` 优雅停止服务并检查残留子进程 | `./scripts/stop-sglang.sh`<br>`./scripts/stop-sglang.sh 30001` |

## 环境变量约定

三个脚本共享一致的环境变量默认值，无需改脚本即可按需覆盖：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `MODEL` | `Qwen/Qwen3-0.6B` | HuggingFace 模型 ID 或本地权重路径 |
| `HOST` | 启动 `0.0.0.0` / 请求 `127.0.0.1` | 监听或请求的目标地址 |
| `PORT` | `30000` | 服务端口 |
| `SGLANG_DIR` | 自动探测 `~/repo/sglang-metal` 或 `~/repo/sglang` | SGLang 源码根目录 |
| `VENV` | `$SGLANG_DIR/sglang-metal/bin/activate` | Python 虚拟环境激活脚本 |
| `HF_ENDPOINT` | `https://hf-mirror.com` | 国内 HuggingFace 镜像加速 |

## 标准工作流

```bash
# 1. 后台启动并等待 /health 就绪
./scripts/start-sglang-mac.sh --daemon

# 2. 发送请求（默认格式化输出并打印 tok/s）
./scripts/ask.sh "用一句话介绍 SGLang"

# 3. 优雅停止并校验端口与子进程释放
./scripts/stop-sglang.sh
```
