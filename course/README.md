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

## 写作规则

- **术语首次出现必须给白话解释**（缩写要展开全称）：对话回答与课件内容同样适用。不确定读者是否认识时，宁可多一句括注。
- 教学示意数字必须标注来源属性（真实实测 / 构造示意），且同页多套示意要声明相互独立。

## 互动精讲

- [chapter-1-llm-intro.html](chapter-1-llm-intro.html) — 第 1 章 LLM 入门完整互动讲解：用开放问题“月亮像什么？”走通 Token → Embedding → Transformer → 概率 → 自回归（含 Token 入门图示与真实切分示例、逐 token 生成演示、概率抽样实验解释“为什么答案有时不同”、维度对照表讲清 d_model/d_k/embedding API 输出维度、位置编码数值小实验），再深入注意力、Q/K/V 来源、多头与因果遮罩、LayerNorm、FFN、现代名词地图与自测题。
- [chapter-2-inference-intro.html](chapter-2-inference-intro.html) — 第 2 章 推理入门互动讲解：训练 vs 推理与 Teacher Forcing、Prefill/Decode 交互慢动作、KV Cache、FLOPs 与带宽计算器、Roofline 交互图、Agent/多轮对话与 RAG 场景、重复 Prefill 对比（明确指出与完整 TTFT 的边界）与自测题。

## 章节练习

- [chapter-2-inference-questions.md](chapter-2-inference-questions.md) — **Task 2**：第 2 章原文 §7.2 五道测试题的参考答案，覆盖训练与推理的区别和联系、Prefill/Decode 的瓶颈、Roofline model 的意义与使用方法，以及 RAG + 长多轮对话金融分析场景。

## 进度

见 [ROADMAP.md](../ROADMAP.md)。
