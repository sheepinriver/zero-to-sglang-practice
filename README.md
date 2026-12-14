# zero-to-sglang-practice

> 跟着 DataWhale 课程打基础，也持续收录课程之外的原理、源码阅读与实践。

## 怎么读这个仓库

| 我想找…                                  | 去哪里                                                            |
| ---------------------------------------- | ----------------------------------------------------------------- |
| 当前学到哪、接下来学什么                 | [ROADMAP.md](ROADMAP.md)                                          |
| 环境怎么搭                               | [environment/](environment/)                                      |
| 启动服务、发请求、**停止服务**的完整流程 | [environment/mac-mlx-setup.md](environment/mac-mlx-setup.md) §3–6 |
| 某个概念是什么、为什么                   | [concepts/](concepts/)                                            |
| 跟着课程的章节笔记                       | [course/](course/)                                                |
| 源码阅读、论文、自选专题                 | [deep-dive/](deep-dive/)                                          |
| 外部资料链接                             | [resources.md](resources.md)                                      |
| 可复用的脚本                             | [scripts/](scripts/)                                              |

## 目录结构

```
zero-to-sglang-practice/
├── README.md            # 本页：总览与导航
├── ROADMAP.md           # 学习进度与待办（活文档，随学习更新）
├── environment/         # 环境与平台：一次性搭建相关
│   ├── README.md
│   └── mac-mlx-setup.md
├── concepts/            # 概念笔记：可独立复用的知识点
│   ├── README.md
│   ├── model-loading.md
│   ├── mlx-mps-metal.md
│   └── build-system.md
├── course/              # DataWhale 课程章节笔记（按课程进度填充）
│   └── README.md
├── deep-dive/           # 自选深入：源码、论文、专题实验
│   └── README.md
├── resources.md         # 外部资源索引
└── scripts/             # 可复用脚本
    ├── README.md
    ├── start-sglang-mac.sh   # 启动服务（MLX 后端，支持 --daemon）
    ├── ask.sh                # 发测试请求（支持流式与 tok/s 统计）
    └── stop-sglang.sh        # 优雅停止服务并验证
```

组织原则：**按知识域归档，不按日期**。一篇笔记放哪个目录，取决于它讲的是什么，而不是它哪天写的——这样一年后依然找得到。

## 当前进度快照

- 课程主线：Part 0（环境）已完成，准备进入 Part I
- 已完成：M1 源码安装验证、首个 SGLang 服务跑通、完整服务生命周期（启动/请求/优雅停止）
- 详见 [ROADMAP.md](ROADMAP.md)

## 实验环境

| 项目     | 配置                                                     |
| -------- | -------------------------------------------------------- |
| 设备     | MacBook / Apple M1                                       |
| 内存     | 16 GB 统一内存                                           |
| 系统     | macOS（MLX 后端要求 14+）                                |
| GPU 后端 | MLX（`SGLANG_USE_MLX=1`），回退为 `torch.mps`            |
| Python   | 3.12（通过 uv 管理）                                     |
| 教学模型 | Qwen/Qwen3-0.6B                                          |
| 源码     | `sgl-project/sglang` 本地 clone（`~/repo/sglang-metal`） |

## 相关资源

集中收录在 [resources.md](resources.md)，包括课程与官方文档。

## 说明

本仓库是个人学习记录，不是课程镜像或官方文档，内容按自己的理解整理，必要时查阅课程与官方资料。
