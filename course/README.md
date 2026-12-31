# 课程笔记

跟着 DataWhale [zero-to-sglang](https://github.com/datawhalechina/zero-to-sglang) 的章节笔记。

## 归档规则

- 互动课件使用 `chapter-序号-主题.html`，独立笔记用主题名，例如 `kv-cache.md`、`radix-attention.md`。
- 讲"是什么/为什么"的通用概念放 [concepts/](../concepts/)；这里是**跟课程进度走的章节笔记**，两者可以互相链接。
- 环境相关的内容（一次性搭建）已经在 [environment/](../environment/)，不重复写在这里。

## 笔记模板

新建章节笔记时可直接复制：

```markdown
# 主题名

> 对应课程：Part X.Y · 日期 · 状态

## 核心问题
这一章要解决什么。

## 关键结论
用自己的话总结，不抄课程原文。

## 代码 / 实验
关键片段和运行结果。

## 踩坑
遇到的问题和解决方式。

## 关联
- 相关概念笔记
- 相关 deep-dive 笔记
```

## 互动精讲

先读[完整学习主线](learning-guide.html)，沿同一条请求理解 23 章的关系。本地打开 [互动课件目录](index.html)，可以按章阅读，也可以跳到某个实验或自测。正文、演示和 [插图](images/) 均可离线使用。上游原文和外部视频需要联网。

### Part I · 基础概念

- [零基础入门 · 注意力如何工作](attention-from-zero.html) — 用五个词元跟着算两层，观察相同的字怎样查到相同的向量、每个位置能看到哪些词元，以及上一层的结果怎样传给下一层。文末附术语对照表。

- [词向量训练与注意力主线](embedding-training.html) — 从一个二维向量算一次训练更新，再衔接 Q/K/V、RoPE 和推理服务。

- [动手训练小型 Transformer](train-transformer.html) — 运行字符级教学模型，跟踪训练与生成；默认数据为自拟重复短句。

**选读路线 · 旋转位置编码（Rotary Position Embedding，RoPE）**

1. 在[第 1 章 · 两个“我”](chapter-1-llm-intro.html#rope)算一遍相同的键如何得到不同分数。
2. 打开[离线互动专题](../deep-dive/rope.html)，逐对旋转四维向量，比较同时转动两边和只转键的点积。用[概念卡](../concepts/rope.md)复习。
3. 在[第 8 章 · 形状追踪器](chapter-8-forward-generation.html#tracker)选择 Qwen3-0.6B，跟踪 1024 维输入怎样变成 16 个 128 维的查询头。

Part I 五章课件已全部完成，按编号顺序读，页脚有上一章/下一章链接，页内可跳转。**每章自测前都放了「概念层级树」**：点开看每个术语挂在谁里面，关系标签分“包含 / 是一种 / 映射到”三种，先对树再答题。

- [chapter-1-llm-intro.html](chapter-1-llm-intro.html) — 第 1 章 LLM 入门完整互动讲解：用开放问题“月亮像什么？”走通 Token → Embedding → Transformer → 概率 → 自回归（含 Token 入门图示与真实切分示例、逐 token 生成演示、概率抽样实验解释“为什么答案有时不同”、维度对照表讲清 d_model/d_k/embedding API 输出维度、位置编码数值小实验），再深入注意力、Q/K/V 来源、多头与因果遮罩、LayerNorm、FFN、现代名词地图与自测题。
- [chapter-2-inference-intro.html](chapter-2-inference-intro.html) — 第 2 章 推理入门互动讲解：训练 vs 推理与 Teacher Forcing、Prefill/Decode 交互慢动作、KV Cache、FLOPs 与带宽计算器、Roofline 交互图、Agent/多轮对话与 RAG 场景、重复 Prefill 对比（明确指出与完整 TTFT 的边界）与自测题。
- [chapter-3-gpu-intro.html](chapter-3-gpu-intro.html) — 第 3 章 GPU 入门互动讲解：把第 2 章"算力 vs 带宽"的账落到硬件——GPU 简史、CPU/GPU 设计哲学、A100 逐层解剖（GPC→TPC→SM→CUDA/Tensor Core 钻取交互）、CUDA 核心与 Tensor Core 术语辨析、SIMT/Warp 分支动画、内存金字塔、Prefill=GEMM / Decode=GEMV 的硬件归因；课程 8 张插图配齐。
- [chapter-4-kv-cache.html](chapter-4-kv-cache.html) — 第 4 章 KV Cache 互动讲解：从 Attention 公式推导为什么只缓存 K/V；用原文极简模型（词表 10、4 维、单层单头）做**分步手算器**，S→softmax→O→候选概率每格可验算；缓存生命周期四阶段动画；Qwen3-4B 显存计算器（含 MiB/MB 单位陷阱卡）；naive 连续显存管理的碎片可视化；§6.2 五道测试题参考答案。
- [chapter-5-benchmark.html](chapter-5-benchmark.html) — 第 5 章 Benchmark 互动讲解：TTFT/TPOT/ITL/E2E 请求时间轴实验（原书 5225ms 例）；并发-吞吐-TTFT 跷跷板与 Goodput 判定；百分位数实验室（注入慢请求看均值骗人、P99 爆炸）；四类请求集与四个官方工具的场景匹配器；9 个常见误区的原因和改法；§6.2 六题参考答案。

### Part II · 动手实现 mini-sglang

本仓库沿用连续编号，第 6–15 章对应上游第二部分第 1–10 章。每章末尾都有互动题和原文练习的参考答案。代码展示的是关键片段，适合边读边追踪数据变化。

| 章节 | 动手试一试 | 练习 |
| --- | --- | --- |
| [第 6 章 · 推理引擎的整体架构](chapter-6-engine-architecture.html) | [追踪请求从排队到结束的状态变化](chapter-6-engine-architecture.html#state-machine) | [自测与答案](chapter-6-engine-architecture.html#quiz) |
| [第 7 章 · 一个请求的旅程](chapter-7-request-journey.html) | [看一句话如何变成编号，再变回文字](chapter-7-request-journey.html#journey) | [自测与答案](chapter-7-request-journey.html#quiz) |
| [第 8 章 · 前向计算与生成](chapter-8-forward-generation.html) | [逐行看模型如何遮住未来的词](chapter-8-forward-generation.html#maskwalk) | [自测与答案](chapter-8-forward-generation.html#quiz) |
| [第 9 章 · 键值缓存的读写与复用](chapter-9-kv-cache-optim.html) | [比较每轮重算和复用历史的工作量](chapter-9-kv-cache-optim.html#work-calculator) | [自测与答案](chapter-9-kv-cache-optim.html#quiz) |
| [第 10 章 · 网络服务与并发请求](chapter-10-http-service.html) | [看两条回复交错到达时如何分发](chapter-10-http-service.html#buffer) | [自测与答案](chapter-10-http-service.html#quiz) |
| [第 11 章 · 连续批处理与调度](chapter-11-continuous-batching.html) | [观察短请求结束后谁能接替它](chapter-11-continuous-batching.html#cb) | [自测与答案](chapter-11-continuous-batching.html#quiz) |
| [第 12 章 · 分页缓存与显存管理](chapter-12-paged-kv-cache.html) | [查块表，找到每个词对应的显存位置](chapter-12-paged-kv-cache.html#paging) | [自测与答案](chapter-12-paged-kv-cache.html#quiz) |
| [第 13 章 · RadixAttention 与前缀缓存](chapter-13-radix-attention.html) | [给两段相似的开头画出共享分支](chapter-13-radix-attention.html#grow) | [自测与答案](chapter-13-radix-attention.html#check) |
| [第 14 章 · 多进程与张量并行](chapter-14-multiprocess-tp.html) | [把同一个矩阵按行、按列切开再合并](chapter-14-multiprocess-tp.html#split) | [自测与答案](chapter-14-multiprocess-tp.html#quiz) |
| [第 15 章 · 投机解码](chapter-15-speculative-decoding.html) | [调节猜中的概率，找出提速的条件](chapter-15-speculative-decoding.html#speed) | [自测与答案](chapter-15-speculative-decoding.html#quiz) |

### Part III · 深入真实 SGLang

第 16–20 章对应上游 Part III 五章。每章含逐节讲解、课程插图、概念层级树、互动练习和全部原章测试题参考答案。

| 章节 | 动手试一试 | 练习 |
| --- | --- | --- |
| [第 16 章 · 注意力后端](chapter-16-attention-backends.html) | [按阶段与模型结构筛选 backend](chapter-16-attention-backends.html#choose) | [自测与答案](chapter-16-attention-backends.html#quiz) |
| [第 17 章 · 量化与低精度推理](chapter-17-quantization.html) | [估算位宽对权重体积的影响](chapter-17-quantization.html#benefits) | [自测与答案](chapter-17-quantization.html#quiz) |
| [第 18 章 · 分层缓存](chapter-18-hierarchical-cache.html) | [比较命中缓存与直接重算的耗时](chapter-18-hierarchical-cache.html#pathdemo) | [自测与答案](chapter-18-hierarchical-cache.html#quiz) |
| [第 19 章 · 横向扩展](chapter-19-scaling-out.html) | [按瓶颈选择并行方式](chapter-19-scaling-out.html#compose) | [自测与答案](chapter-19-scaling-out.html#quiz) |
| [第 20 章 · Prefill-Decode 分离](chapter-20-pd-disaggregation.html) | [估算 KV 交接时间](chapter-20-pd-disaggregation.html#cost) | [自测与答案](chapter-20-pd-disaggregation.html#quiz) |

### Part IV · 参与开源

第 21–23 章对应上游 Part IV 三章（用 Cookbook 部署、Profiling 与 Trace 分析、SGLang PR 工作流）。每章含逐节讲解、课程插图、概念层级树、互动练习和全部原章测试题参考答案；第 23 章末尾附全书主线回顾。

| 章节 | 动手试一试 | 练习 |
| --- | --- | --- |
| [第 21 章 · 用 Cookbook 部署](chapter-21-cookbook-deploy.html) | [五连问向导合成启动命令并三步验证](chapter-21-cookbook-deploy.html#decide) | [自测与答案](chapter-21-cookbook-deploy.html#quiz) |
| [第 22 章 · Profiling 与 Trace 分析](chapter-22-profiling-trace.html) | [在 trace 时间线上找空隙、重复与依赖](chapter-22-profiling-trace.html#trace) | [自测与答案](chapter-22-profiling-trace.html#quiz) |
| [第 23 章 · SGLang PR 工作流](chapter-23-pr-workflow.html) | [走一遍 PR 生命周期 + review 往返演练](chapter-23-pr-workflow.html#lifecycle) | [自测与答案 + 全书回顾](chapter-23-pr-workflow.html#quiz) |

## 章节练习

- [chapter-2-inference-questions.md](chapter-2-inference-questions.md) — **Task 2**：第 2 章原文 §7.2 五道测试题的参考答案，覆盖训练与推理的区别和联系、Prefill/Decode 的瓶颈、Roofline model 的意义与使用方法，以及 RAG + 长多轮对话金融分析场景。
- 第 3、4、5 章的测试题参考答案已内置在各章课件最后一页（"原文测试题参考答案"折叠区），不再单独建 md 文件；如需提交平台用的纯文本答案，可从课件中复制。

## 进度

见 [ROADMAP.md](../ROADMAP.md)。
