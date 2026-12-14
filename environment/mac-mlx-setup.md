# M1 Mac 源码安装 SGLang

> Part 0.2 · 状态：进行中（命令已整理，待完整验证）· 进度见 [ROADMAP.md](../ROADMAP.md)

本课目标：在自己的 M1 Mac 上跑起 Qwen3-0.6B，发出第一个推理请求。设备是 MacBook M1 / 16 GB，无 NVIDIA GPU，走 MLX 后端。

## 1. 为什么不能直接 pip install

SGLang 默认的 `pyproject.toml` 依赖清单是给 NVIDIA + CUDA 机器写的（flashinfer、CUDA kernel 等）。M1 没有 CUDA，官方为 Apple Silicon 准备了另一份清单 `pyproject_other.toml`，里面是 MLX / MPS 依赖。

所以安装分两步：先把依赖清单换成 Mac 版，再安装。这两条命令的含义见 [build-system.md](../concepts/build-system.md)。

## 2. 安装步骤

```bash
git clone https://github.com/sgl-project/sglang.git
cd sglang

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

## 4. 第一次启动为什么会下载模型

见 [model-loading.md](../concepts/model-loading.md)：传的是 HuggingFace 模型 ID 而非本地路径，框架查缓存未命中就自动下载。

## 5. 验证请求

```bash
curl -s http://localhost:30000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"Qwen/Qwen3-0.6B","messages":[{"role":"user","content":"用一句话介绍你自己"}]}'
```

也可用 [`scripts/ask.sh`](../scripts/ask.sh)。

## 6. 16 GB 统一内存能跑多大的模型

| 模型 | 4bit 后占用 | M1 16 GB |
| --- | --- | --- |
| 0.6B | ~0.3 GB | 很轻松 |
| 7B | ~4–5 GB | 可以 |
| 14B | ~8–9 GB | 勉强，挤占系统内存 |
| 32B+ | ~20 GB | 不行 |

量化用法：直接用 `mlx-community/<model>-4bit` 仓库，或加 `--quantization mlx_q4` 让加载时实时量化。

## 7. 已知限制

- M1 是初代芯片，Metal 性能弱于 M3/M4；吞吐适合学习验证，不适合生产。
- 统一内存由 CPU/GPU 共享，模型权重与 KV Cache 抢同一块内存，跑大模型很快见底。
- 没有 CUDA graph、默认无 overlap scheduling。

## 8. 进度

安装与验证的勾选清单统一放在 [ROADMAP.md](../ROADMAP.md)，避免两处维护。
