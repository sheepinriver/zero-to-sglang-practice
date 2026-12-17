# Roadmap

> 活文档：记录当前学到哪、接下来学什么。每次推进后回来勾一下。
>
> 这里是进度与待办的**唯一维护处**；README 的"学习进度"表是它的概览，具体知识写在对应目录的笔记里。

## 课程主线：DataWhale zero-to-sglang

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

- [ ] 引擎整体架构
- [ ] 请求生命周期
- [ ] Forward Pass 与生成
- [ ] KV Cache 实现
- [ ] HTTP 与并发请求
- [ ] 连续批处理与调度器
- [ ] Paged KV Cache
- [ ] RadixAttention 与前缀缓存
- [ ] 多进程与张量并行
- [ ] 投机解码

### Part III · 深入真实 SGLang

- [ ] Attention 后端
- [ ] 量化与低精度推理
- [ ] 分层缓存
- [ ] DP Attention / EP / PP
- [ ] Prefill-Decode 分离

### Part IV · 参与开源

- [ ] Profiling 与 trace 分析
- [ ] SGLang PR 流程

## 自选深入（课程之外）

> 任何来源的 SGLang 知识 —— 源码阅读、论文、技术文章、实验，都可以开一条。笔记放 [deep-dive/](deep-dive/)。

- [ ] 读一遍 SGLang 的 scheduler 源码
- [ ] HuggingFace 模型加载机制 → [concepts/model-loading.md](concepts/model-loading.md)（已有基础）
- [ ] 对比 MLX / MPS / CUDA 三条后端路线 → [concepts/mlx-mps-metal.md](concepts/mlx-mps-metal.md)（已有基础）

## 图例

`[x]` 完成 · `[ ]` 未开始 / 进行中（推进时再勾）
