# MLX / MPS / Metal 是什么

> 概念笔记 · 2026-12-14

根本背景：NVIDIA 的 CUDA 在 Mac 上用不了，所以 Apple Silicon 上跑 AI 计算要靠苹果自己和技术社区提供的替代方案。三者是同一技术栈的不同层。

## 技术栈（从下到上）

```
SGLang 推理框架
    │
    ├── MLX      Apple 官方框架（SGLang 首选后端）
    └── MPS      PyTorch 的 Metal 后端（回退方案）
              │
           Metal      Apple 的 GPU 计算接口（相当于 Mac 上的 CUDA 驱动层）
              │
    M1 芯片 + 统一内存（CPU/GPU 共享内存）
```

## Metal

苹果提供的底层 GPU 计算接口，是最靠近硬件的一层。相当于 Mac 上的"CUDA 驱动层"，用户不直接使用，MLX 和 MPS 都建立在它之上。

## MLX

Apple 官方 2023 年开源的机器学习框架，专为 M 系列芯片从零设计，API 风格类似 PyTorch。直接利用 Metal 和统一内存，是苹果生态里"正统"的深度学习方案。

- 在 SGLang 里是**首选后端**，由 `SGLANG_USE_MLX=1` 开启
- 速度快，支持 4bit 量化（`mlx-community/<model>-4bit`）

## MPS

全称 Metal Performance Shaders，是 PyTorch 内置的 Apple GPU 后端。写 `device="mps"` 走的就是它——让 PyTorch 能在 Mac GPU 上跑。

- 在 SGLang 里是**回退方案**：不设 `SGLANG_USE_MLX=1` 时退回 `torch.mps`，官方明确说支持度和性能都更差。

## 对我们的意义

| 概念 | 角色 | 我们要做什么 |
| --- | --- | --- |
| MLX | 首选后端 | 启动时加 `SGLANG_USE_MLX=1` |
| MPS | 回退后端 | 知道即可，正常用不到 |
| Metal | 底层接口 | 无需直接操作 |

装依赖时的 `[all_mps]` 装的就是 MLX / MPS 两套库；启动时的 `SGLANG_USE_MLX=1` 选的是 MLX 这条路。

> Intel 芯片的 Mac 不在 MLX 支持范围内。
