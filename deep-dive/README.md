# 自选深入

课程之外的 SGLang 知识：源码阅读、论文、技术文章、专题实验。任何来源都可以，不局限于 DataWhale。

## 互动专题

### [旋转位置编码（Rotary Position Embedding，RoPE）](rope.html)

从[第 1 章的两个“我”](../course/chapter-1-llm-intro.html#rope)出发，用“家”的查询分别给它们打分。下载或直接打开 `rope.html` 即可离线操作。

- [四维旋转](rope.html#four) · 分别转 90° 和 180°，检查长度和还原结果。
- [点积对照实验](rope.html#proof) · 把查询和键一起平移，再试只转键，逐项核对分数。
- [Qwen3-0.6B 实现](rope.html#qwen) · 找出第 61 对坐标，用 Python 复算，再到[第 8 章](../course/chapter-8-forward-generation.html#tracker)核对各头形状。
- [四题自测](rope.html#quiz) · [概念卡](../concepts/rope.md) · [论文与源码](rope.html#sources)

## 归档规则

- 一篇一个专题，文件名用主题名，例如 `scheduler-source-reading.md`、`mlx-vs-cuda-benchmark.md`。
- 和 concepts/ 的区别：concepts 是**短小、独立、可复用**的概念卡片；这里是**需要展开的深入探究**（源码走读、实验对比、长文总结）。
- 一个小概念查清楚就够了 → concepts/；需要读代码、做实验、反复推敲 → deep-dive/。

## 笔记模板

```markdown
# 专题名

> 日期 · 来源（仓库 / 论文 / 文章）· 状态

## 背景与问题
为什么要深入这个主题。

## 过程
读代码 / 做实验的步骤与关键发现。

## 结论
最终理解，以及和课程内容的联系。

## 参考
具体链接、commit hash、版本号。
```

## 候选专题

想法先记在 [ROADMAP.md](../ROADMAP.md) 的"自选深入"里，开始写时再移到本目录。
