# M1 Mac 源码安装 SGLang

> Part 0.2 · 本篇进度以 [ROADMAP.md](../ROADMAP.md) 为准（不在多处维护状态）

本课目标：在自己的 M1 Mac 上跑起 Qwen3-0.6B，发出第一个推理请求，再干净地把它关掉。设备是 MacBook M1 / 16 GB，无 NVIDIA GPU，走 MLX 后端。

## 1. 为什么不能直接 pip install

SGLang 默认的 `pyproject.toml` 依赖清单是给 NVIDIA + CUDA 机器写的（flashinfer、CUDA kernel 等）。M1 没有 CUDA，官方为 Apple Silicon 准备了另一份清单 `pyproject_other.toml`，里面是 MLX / MPS 依赖。

所以安装分两步：先把依赖清单换成 Mac 版，再安装。这两条命令的含义见 [build-system.md](../concepts/build-system.md)。

## 2. 安装步骤

```bash
git clone https://github.com/sgl-project/sglang.git ~/repo/sglang-metal
cd ~/repo/sglang-metal

# 建虚拟环境（Python 3.12）
uv venv -p 3.12 sglang-metal
source sglang-metal/bin/activate

# 关键：换成 Mac 专用依赖清单
rm -f python/pyproject.toml
mv python/pyproject_other.toml python/pyproject.toml

# 以可编辑模式安装 python 包 + all_mps 依赖组
uv pip install -e "python[all_mps]"
```

> （可选）编译原生 Metal kernel 需要完整版 Xcode，仅有 Command Line Tools 不够：`sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`

> 前提：Apple Silicon + macOS 14+，PyTorch 2.13.x，MLX 0.32.0+。

## 3. 启动服务

```bash
export HF_ENDPOINT=https://hf-mirror.com   # 国内下载模型加速

SGLANG_USE_MLX=1 python -m sglang.launch_server \
  --model-path Qwen/Qwen3-0.6B \
  --disable-decode-cuda-graph --disable-prefill-cuda-graph \
  --host 0.0.0.0 --port 30000
```

三个参数的必要性：

- `SGLANG_USE_MLX=1`：选 MLX 后端；不设则回退到 `torch.mps`，支持度和性能都更差。
- 两个 `--disable-*-cuda-graph`：Mac 没有 CUDA graph，必须关掉。

仓库里的 [`scripts/start-sglang-mac.sh`](../scripts/start-sglang-mac.sh) 已把这套配置打包。

### 前台运行 vs 后台运行

上面那条命令是**前台运行**：日志直接打到终端，关服务按 `Ctrl+C`。第一次验证用这种方式最直观。

要长期跑（关掉终端后服务继续），可直接用脚本的 `--daemon` 模式（自动写入 `sglang.pid` / `sglang.log` 并轮询 `/health` 就绪）：

```bash
./scripts/start-sglang-mac.sh --daemon
```

等价的手动后台命令如下：

```bash
nohup env SGLANG_USE_MLX=1 python -m sglang.launch_server \
  --model-path Qwen/Qwen3-0.6B \
  --disable-decode-cuda-graph --disable-prefill-cuda-graph \
  --host 0.0.0.0 --port 30000 > sglang.log 2>&1 &

echo $! > sglang.pid    # 记下 PID，后面关闭要用
tail -f sglang.log      # 看启动日志，出现 "Application startup complete" 即可用
```

后台运行一定要记下 PID 或端口——这是第 6 节能不能干净关掉的前提。

## 4. 第一次启动为什么会下载模型

见 [model-loading.md](../concepts/model-loading.md)：传的是 HuggingFace 模型 ID 而非本地路径，框架查缓存未命中就自动下载。

## 5. 验证请求

确认服务真的活着，再谈关闭：

```bash
# 健康检查（不触发生成，最快）
curl -s http://localhost:30000/health

# 实际推理请求
curl -s http://localhost:30000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"Qwen/Qwen3-0.6B","messages":[{"role":"user","content":"用一句话介绍你自己"}]}'
```

也可用 [`scripts/ask.sh`](../scripts/ask.sh) 发请求（默认提取回复正文并统计耗时与 `tok/s`，支持 `--stream` 流式输出和 `--raw` 原始 JSON）：

```bash
./scripts/ask.sh "用一句话介绍你自己"
./scripts/ask.sh --stream "解释一下 KV Cache"
```

## 6. 停止服务（只学启动是半成品）

服务退出时要释放内存和 KV Cache。**M1 是统一内存**，残留进程会一直占着 RAM，导致下次启动 OOM 或整机卡顿——所以关闭必须走**优雅退出**，不要上来就 `kill -9`。官方做法是发 **SIGINT**。

### 情况 A：前台运行 → `Ctrl+C`

在服务所在终端按 `Ctrl+C`（等同 SIGINT）。正常会看到：

```
INFO: Shutting down
INFO: Waiting for application shutdown.
INFO: Application shutdown complete.
```

### 情况 B：后台运行 → 给 PID 发 SIGINT

```bash
# 用启动时记下的 PID
kill -SIGINT "$(cat sglang.pid)"

# 忘了记 PID，就用端口反查（macOS / Linux 通用）
PID=$(lsof -ti tcp:30000)
kill -SIGINT "$PID"
```

### 关闭后必须验证

这一步不能省：

```bash
ps -p "$PID"           # 应显示 No such process
lsof -i tcp:30000      # 应无输出
```

> **已知坑**：社区反馈过 `Ctrl+C` 后 scheduler 子进程仍存活、继续占内存，需要手动 kill。所以别以为终端退了就完事，一定用 `ps` / `lsof` 确认进程真的没了。

### 实在关不掉再升级

SIGINT 无效时依次升级，SIGKILL 永远放最后：

```bash
kill -TERM "$PID"      # 给服务时间收尾、释放内存
sleep 5
kill -9 "$PID"         # 最后手段：可能留下残留进程
```

[`scripts/stop-sglang.sh`](../scripts/stop-sglang.sh) 把"端口定位 → SIGINT → 等待 → SIGTERM → SIGKILL → 验证"打包成一条命令：

```bash
./scripts/stop-sglang.sh          # 默认按 30000 端口
./scripts/stop-sglang.sh 30001    # 指定端口
```

### 端口被占用但找不到自己的服务

```bash
lsof -i tcp:30000      # 看谁占着
kill -SIGINT <PID>     # 确认是自己的进程后关闭
```

## 7. 16 GB 统一内存能跑多大的模型

| 模型 | 4bit 后占用 | M1 16 GB |
| --- | --- | --- |
| 0.6B | ~0.3 GB | 很轻松 |
| 7B | ~4–5 GB | 可以 |
| 14B | ~8–9 GB | 勉强，挤占系统内存 |
| 32B+ | ~20 GB | 不行 |

量化用法：直接用 `mlx-community/<model>-4bit` 仓库，或加 `--quantization mlx_q4` 让加载时实时量化。

## 8. 已知限制

- M1 是初代芯片，Metal 性能弱于 M3/M4；吞吐适合学习验证，不适合生产。
- 统一内存由 CPU/GPU 共享，模型权重与 KV Cache 抢同一块内存，跑大模型很快见底。
- 没有 CUDA graph、默认无 overlap scheduling。
- 关闭服务后可能残留 scheduler 子进程占内存，务必按第 6 节验证。

## 9. 进度

安装与验证的勾选清单统一放在 [ROADMAP.md](../ROADMAP.md)，避免两处维护。
