# 为什么首次启动会自动下载模型

> 概念笔记 · 2026-12-14

## 现象

启动 SGLang 时传 `--model-path Qwen/Qwen3-0.6B`，第一次会自动从 HuggingFace 下载；第二次不再下载，直接从本地加载。

## 原因

`Qwen/Qwen3-0.6B` 是一个 **HuggingFace 模型仓库 ID**（组织名/模型名），不是本地路径。SGLang（通过底层的 huggingface_hub）看到这种格式就会：

1. 解析为 Hub 上的仓库地址
2. 查本地缓存 `~/.cache/huggingface/hub/`
3. 未命中 → 自动下载 config、tokenizer、`model.safetensors` 权重
4. 写入缓存，后续启动命中缓存直接加载

所以"第一次下载"是缓存从无到有的过程，不是 SGLang 的特殊行为。vLLM、transformers 传 HF 模型 ID 时都一样。

## 想控制这个行为

- **关掉自动下载 / 固定模型**：先用 `modelscope download` 或 `huggingface-cli download` 下好，再传本地路径：
  ```bash
  --model-path /path/to/Qwen3-0.6B
  ```
- **国内加速**：启动前设镜像 `export HF_ENDPOINT=https://hf-mirror.com`；或用 ModelScope：`export SGLANG_USE_MODELSCOPE=true`。
- **换机器/重置系统盘**：缓存丢失会重新下载。把模型下到固定目录并传本地路径，可避免重复下载。

## 为什么教学模型选 0.6B

权重（bf16）约 1.2 GB，一两分钟下完，单张消费卡甚至 CPU 都能跑，适合演示。换成 7B/72B 就是几十到上百 GB，下载时间和显存要求完全不同。
