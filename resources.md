# 资源索引

学习过程中用到的外部资料，集中在这里，避免散落在各篇笔记里。

## 课程

- [DataWhale · zero-to-sglang](https://github.com/datawhalechina/zero-to-sglang) — 学习主线
- [课程在线阅读](https://datawhalechina.github.io/zero-to-sglang/)
- [mini-sglang 参考实现](https://github.com/sgl-project/mini-sglang)

## 官方文档

- [SGLang GitHub](https://github.com/sgl-project/sglang)
- [SGLang 文档](https://docs.sglang.io/)
- [Apple Metal / MLX 后端文档](https://docs.sglang.io/docs/hardware-platforms/apple_metal) — Mac 路线关键资料
- [安装指南](https://docs.sglang.io/docs/get-started/install)

## 平台与工具

- HuggingFace 镜像：`HF_ENDPOINT=https://hf-mirror.com`
- ModelScope：`SGLANG_USE_MODELSCOPE=true`
- [uv](https://docs.astral.sh/uv/)（Python 包管理器）

## 视频伴读（Transformer / LLM 直觉）

- [Transformers, the tech behind LLMs](https://www.youtube.com/watch?v=wjZofJX0v4M) — 3Blue1Brown 深度学习第 5 章；预测下一个词、词向量、注意力总览，配合 chapter-1 的 01–04 节
- [Attention in transformers, step-by-step](https://www.youtube.com/watch?v=eMlx5fFNoYc) — 3Blue1Brown 深度学习第 6 章；Q/K/V 逐步手算，配合 chapter-1 第 05 节的手算表
- [Visualizing transformers and attention](https://www.youtube.com/watch?v=KJtZARuO3JY) — Grant Sanderson TNG 大会演讲（58 分钟）；动画总复习

- [《从零看懂 Transformer》第 5 集](https://www.bilibili.com/video/BV1chxz61E55/) — 配合[第 1 章的两个“我”](course/chapter-1-llm-intro.html#rope)，从二维旋转过渡到 128 维。

详细对应关系见 [chapter-1 第 09 节「视频伴读」](course/chapter-1-llm-intro.html)。

## 旋转位置编码（Rotary Position Embedding，RoPE）

- [RoFormer §3.2.2](https://arxiv.org/html/2104.09864v5#S3.SS2.SSS2) — 公式（15）和（16）给出高维旋转和相对位置关系，配合[点积实验](deep-dive/rope.html#proof)。
- [Qwen3-0.6B 配置](https://huggingface.co/Qwen/Qwen3-0.6B/blob/main/config.json) — 核对头数、每头宽度和频率底数，对应[第 8 章形状追踪器](course/chapter-8-forward-generation.html#tracker)。
- Hugging Face Transformers v4.51.3 的 [Qwen3 实现](https://github.com/huggingface/transformers/blob/v4.51.3/src/transformers/models/qwen3/modeling_qwen3.py#L91-L121)和[默认频率计算](https://github.com/huggingface/transformers/blob/v4.51.3/src/transformers/modeling_rope_utils.py#L110-L122) — 核对[第 61 对坐标](deep-dive/rope.html#qwen)的下标、角度与写回位置。

> 发现新资料随时往这里加，一条一行，注明它解决什么问题。
