# 概念笔记

短小、独立、可复用的概念卡片，重点回答"是什么 / 为什么"。

## 已收录卡片

| 笔记 | 一句话结论 |
| --- | --- |
| [rope.md](rope.md) | 128 维查询和键如何两两旋转，为什么算点积时可以只转键 |
| [mlx-mps-metal.md](mlx-mps-metal.md) | Metal 是底层 GPU 接口，MLX 是 Apple 原生首选后端（`SGLANG_USE_MLX=1`），MPS 是 PyTorch 回退后端 |
| [build-system.md](build-system.md) | 为什么 Mac 源码安装要先用 `pyproject_other.toml` 替换默认 CUDA 版 `pyproject.toml` |
| [model-loading.md](model-loading.md) | 传入 HuggingFace 模型 ID 时首次自动下载并缓存到 `~/.cache/huggingface/hub/` 的机制与加速方法 |

## 归档规则

- 一张卡片讲透一个独立问题，控制在 1–3 分钟读完。
- 和其他目录的边界：
  - 跟着课程章节走的完整笔记 → [course/](../course/)
  - 需要长文走读源码、跑对比实验的专题 → [deep-dive/](../deep-dive/)

## 卡片模板

```markdown
# 概念 / 问题标题

> 概念笔记 · YYYY-MM-DD

## 现象 / 背景
遇到什么现象，或者这个概念出现在什么上下文里。

## 核心原理
用自己的话拆解"是什么 / 为什么"。

## 对我们的意义
实际操作时该怎么做、改哪个参数。
```
