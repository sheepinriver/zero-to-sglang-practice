# 课程笔记

跟着 DataWhale [zero-to-sglang](https://github.com/datawhalechina/zero-to-sglang) 的章节笔记。

## 归档规则

- 一章（或一个主题）一篇，文件名用主题名，不用序号或日期，例如 `kv-cache.md`、`radix-attention.md`。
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

- [attention-from-zero.html](attention-from-zero.html) — 第 1 章前置垫层（零基础版）：不预设任何词汇，用"字变数字、两种动作、谁能看谁、干满 32 遍"四块地基建到能听懂第 1 章；含人话↔黑话对照表。

Part I 五章课件已全部完成，按编号顺序读，页脚有上一章/下一章链接，页内可跳转。**每章自测前都放了「概念层级树」**：点开看每个术语挂在谁里面，关系标签分“包含 / 是一种 / 映射到”三种，先对树再答题。

- [chapter-1-llm-intro.html](chapter-1-llm-intro.html) — 第 1 章 LLM 入门完整互动讲解：用开放问题“月亮像什么？”走通 Token → Embedding → Transformer → 概率 → 自回归（含 Token 入门图示与真实切分示例、逐 token 生成演示、概率抽样实验解释“为什么答案有时不同”、维度对照表讲清 d_model/d_k/embedding API 输出维度、位置编码数值小实验），再深入注意力、Q/K/V 来源、多头与因果遮罩、LayerNorm、FFN、现代名词地图与自测题。
- [chapter-2-inference-intro.html](chapter-2-inference-intro.html) — 第 2 章 推理入门互动讲解：训练 vs 推理与 Teacher Forcing、Prefill/Decode 交互慢动作、KV Cache、FLOPs 与带宽计算器、Roofline 交互图、Agent/多轮对话与 RAG 场景、重复 Prefill 对比（明确指出与完整 TTFT 的边界）与自测题。
> 课件所用课程原图已镜像到 [images/](images/)（18 张，来自上游仓库 `course-material/ch/part1/images/`），离线打开也能看图；图注里保留上游原链。

- [chapter-3-gpu-intro.html](chapter-3-gpu-intro.html) — 第 3 章 GPU 入门互动讲解：把第 2 章"算力 vs 带宽"的账落到硬件——GPU 简史、CPU/GPU 设计哲学、A100 逐层解剖（GPC→TPC→SM→CUDA/Tensor Core 钻取交互）、CUDA 核心与 Tensor Core 术语辨析、SIMT/Warp 分支动画、内存金字塔、Prefill=GEMM / Decode=GEMV 的硬件归因；课程 8 张插图配齐。
- [chapter-4-kv-cache.html](chapter-4-kv-cache.html) — 第 4 章 KV Cache 互动讲解：从 Attention 公式推导为什么只缓存 K/V；用原文极简模型（词表 10、4 维、单层单头）做**分步手算器**，S→softmax→O→候选概率每格可验算；缓存生命周期四阶段动画；Qwen3-4B 显存计算器（含 MiB/MB 单位陷阱卡）；naive 连续显存管理的碎片可视化；§6.2 五道测试题参考答案。
- [chapter-5-benchmark.html](chapter-5-benchmark.html) — 第 5 章 Benchmark 互动讲解：TTFT/TPOT/ITL/E2E 请求时间轴实验（原书 5225ms 例）；并发-吞吐-TTFT 跷跷板与 Goodput 判定；百分位数实验室（注入慢请求看均值骗人、P99 爆炸）；四类请求集与四个官方工具的场景匹配器；9 大误区翻牌卡；§6.2 六题参考答案。

## 章节练习

- [chapter-2-inference-questions.md](chapter-2-inference-questions.md) — **Task 2**：第 2 章原文 §7.2 五道测试题的参考答案，覆盖训练与推理的区别和联系、Prefill/Decode 的瓶颈、Roofline model 的意义与使用方法，以及 RAG + 长多轮对话金融分析场景。
- 第 3、4、5 章的测试题参考答案已内置在各章课件最后一页（"原文测试题参考答案"折叠区），不再单独建 md 文件；如需提交平台用的纯文本答案，可从课件中复制。

## 进度

见 [ROADMAP.md](../ROADMAP.md)。
