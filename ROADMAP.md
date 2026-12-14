# Roadmap

> 活文档：记录当前学到哪、接下来学什么。每次推进后回来勾一下，README 里的"进度快照"也同步更新。
>
> 这里只放**进度与待办**，具体知识写在对应目录的笔记里。

## 课程主线：DataWhale zero-to-sglang

课程结构参考 [官方仓库](https://github.com/datawhalechina/zero-to-sglang)，笔记按主题归到本仓库对应目录。

### Part 0 · 开始之前

- [x] 环境选型：租卡平台 / Colab / 本地 Mac → [environment/platform-selection.md](environment/platform-selection.md)
- [ ] 部署第一个 SGLang 服务（跑通 Qwen3-0.6B 首次推理）
- [ ] M1 源码安装完成并验证 → [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md)
- [ ] 完整服务生命周期：启动 → 健康检查/请求 → 优雅停止并验证 → [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md) §3–6 · [scripts/stop-sglang.sh](scripts/stop-sglang.sh)

### Part I · 基础概念

- [ ] LLM 与 Transformer 回顾
- [ ] 推理：Prefill / Decode、compute-bound / memory-bound
- [ ] GPU 基础
- [ ] KV Cache
- [ ] Benchmark 指标：TTFT / TPOT / ITL / Goodput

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

## 待整理成笔记的问题

想到但还没查清的问题先列在这，查明白后转正成 concepts/ 或 deep-dive/ 里的笔记：

- SGLang 在 M1 上的实际吞吐大概什么量级？（目前只有定性判断，没有实测数据）
- KV Cache 在统一内存架构下和独立显存的行为差异

## 图例

`[x]` 完成 · `[ ]` 未开始 / 进行中（推进时再勾）
