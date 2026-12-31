# Roadmap

> 活文档：记录当前学到哪、接下来学什么。每次推进后回来勾一下。
>
> 这里是进度与待办的**唯一维护处**。勾选表示个人学习完成，课件就绪时保留原来的勾选状态。

## 课程主线：DataWhale zero-to-sglang

[从一句问题到推理服务](course/learning-guide.html)串联 23 章与配套视频。

课程结构参考 [官方仓库](https://github.com/datawhalechina/zero-to-sglang)，笔记按主题归到本仓库对应目录。

### Part 0 · 开始之前

- [x] 0.1 开源伦理与开源精神（通读，无笔记）
- [x] 0.2 部署第一个 SGLang Server —— M1 源码安装与验证 → [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md) §1–2
- [x] 0.2 部署第一个 SGLang Server —— 跑通 Qwen3-0.6B 首次推理 → [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md) §3–5
- [x] 0.2 部署第一个 SGLang Server —— 完整服务生命周期（启动/请求/优雅停止并验证） → [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md) §3–6 · [scripts/stop-sglang.sh](scripts/stop-sglang.sh)

### Part I · 基础概念

- [ ] LLM 与 Transformer 回顾 → [第 1 章互动精讲](course/chapter-1-llm-intro.html)
- [ ] 推理：Prefill / Decode、compute-bound / memory-bound → [第 2 章互动精讲](course/chapter-2-inference-intro.html) · [Task 2 · 5 道测试题答案](course/chapter-2-inference-questions.md)
- [ ] GPU 基础 → [第 3 章互动精讲](course/chapter-3-gpu-intro.html)
- [ ] KV Cache → [第 4 章互动精讲](course/chapter-4-kv-cache.html)
- [ ] Benchmark 指标：TTFT / TPOT / ITL / Goodput → [第 5 章互动精讲](course/chapter-5-benchmark.html)

### Part II · 手搓 mini-sglang

[互动课件目录](course/index.html#part2) · [按实验和练习查找](course/README.md)

- [x] 引擎整体架构 → [第 6 章互动精讲](course/chapter-6-engine-architecture.html)
- [x] 请求生命周期 → [第 7 章互动精讲](course/chapter-7-request-journey.html)
- [x] Forward Pass 与生成 → [第 8 章互动精讲](course/chapter-8-forward-generation.html)
- [x] KV Cache 实现 → [第 9 章互动精讲](course/chapter-9-kv-cache-optim.html)
- [x] HTTP 与并发请求 → [第 10 章互动精讲](course/chapter-10-http-service.html)
- [x] 连续批处理与调度器 → [第 11 章互动精讲](course/chapter-11-continuous-batching.html)
- [x] Paged KV Cache → [第 12 章互动精讲](course/chapter-12-paged-kv-cache.html)
- [x] RadixAttention 与前缀缓存 → [第 13 章互动精讲](course/chapter-13-radix-attention.html)
- [x] 多进程与张量并行 → [第 14 章互动精讲](course/chapter-14-multiprocess-tp.html)
- [x] 投机解码 → [第 15 章互动精讲](course/chapter-15-speculative-decoding.html)

### Part III · 深入真实 SGLang

[互动课件目录](course/index.html#part3) · 第 16–20 章课件、互动演示与原章习题参考答案已完成

- [x] Attention 后端 → [第 16 章互动精讲](course/chapter-16-attention-backends.html)
- [x] 量化与低精度推理 → [第 17 章互动精讲](course/chapter-17-quantization.html)
- [x] 分层缓存 → [第 18 章互动精讲](course/chapter-18-hierarchical-cache.html)
- [x] DP Attention / EP / PP → [第 19 章互动精讲](course/chapter-19-scaling-out.html)
- [x] Prefill-Decode 分离 → [第 20 章互动精讲](course/chapter-20-pd-disaggregation.html)

### Part IV · 参与开源

[互动课件目录](course/index.html#part4) · 第 21–23 章课件、互动演示与原章习题参考答案已完成

- [ ] 用 Cookbook 部署 SGLang → [第 21 章互动精讲](course/chapter-21-cookbook-deploy.html)
- [ ] Profiling 与 trace 分析 → [第 22 章互动精讲](course/chapter-22-profiling-trace.html)
- [ ] SGLang PR 流程 → [第 23 章互动精讲](course/chapter-23-pr-workflow.html)

## 自选深入（课程之外）

> 任何来源的 SGLang 知识 —— 源码阅读、论文、技术文章、实验，都可以开一条。笔记放 [deep-dive/](deep-dive/)。

- [ ] 动手训练小型 Transformer → [实验与代码](course/train-transformer.html)
- [ ] 词向量训练与注意力入门 → [手算与练习](course/embedding-training.html)
- [ ] 旋转位置编码（RoPE）与 Qwen3-0.6B 的 64 对坐标 → [互动专题](deep-dive/rope.html) · [概念卡](concepts/rope.md)
- [ ] 读一遍 SGLang 的 scheduler 源码
- [ ] HuggingFace 模型加载机制 → [concepts/model-loading.md](concepts/model-loading.md)（已有基础）
- [ ] 对比 MLX / MPS / CUDA 三条后端路线 → [concepts/mlx-mps-metal.md](concepts/mlx-mps-metal.md)（已有基础）

## 图例

`[x]` 完成 · `[ ]` 未开始 / 进行中（推进时再勾）
