# zero-to-sglang-practice

> 跟着 DataWhale [zero-to-sglang](https://github.com/datawhalechina/zero-to-sglang) 课程打基础，也持续收录课程之外的原理、源码阅读与实践。个人长期积累的知识库，不是按天打卡的日志，也不是课程镜像或官方文档。

## 仓库导航

每个入口对应一个板块，板块之间是**并列的知识域**，不存在层层递进关系——课程学习按 [ROADMAP.md](ROADMAP.md) 独立推进。

| 板块 | 放什么 | 入口 |
| --- | --- | --- |
| 进度 | 当前学到哪、接下来学什么（唯一的进度维护处） | [ROADMAP.md](ROADMAP.md) |
| 环境 | 机器环境的一次性搭建与服务运维 | [environment/](environment/) |
| 概念 | 短小、独立、可复用的概念卡片 | [concepts/](concepts/) |
| 课程 | 跟 DataWhale 章节走的笔记 | [course/](course/) |
| 深入 | 源码走读、论文、自选专题实验 | [deep-dive/](deep-dive/) |
| 脚本 | 高频操作固化成的可执行脚本 | [scripts/](scripts/) |
| 资源 | 外部资料链接索引 | [resources.md](resources.md) |

各板块内部有自己的索引文件（如 [environment/README.md](environment/README.md)、[concepts/README.md](concepts/README.md)），具体某篇笔记、某个章节的细节在板块内查，不堆到这一层。

## 学习入口

个人学习进度与待办统一记录在 [ROADMAP.md](ROADMAP.md)。把仓库下载到本机后，直接用浏览器打开 [互动课件目录](course/index.html)，无需启动推理服务。

- [零基础预习](course/attention-from-zero.html) · 从一句话看懂注意力。
- [第一部分 · 基础概念](course/index.html#part1) · 第 1–5 章，从模型生成到性能测试。
- [第二部分 · 动手实现 mini-sglang](course/index.html#part2) · 第 6–15 章，从请求进入引擎到投机解码。
- [第三部分 · 深入真实 SGLang](course/index.html#part3) · 第 16–20 章，注意力后端、量化、分层缓存、横向扩展与 PD 分离。
- [本机部署实践](environment/mac-mlx-setup.md) · 在 M1 Mac 上跑通 Qwen3-0.6B，配套 [服务脚本](scripts/)。

## 组织原则

- **按知识域归档，不按日期**：一篇笔记放哪个目录，取决于它讲的是什么，而不是它哪天写的——一年后依然找得到。
- **进度只在一处维护**：只在 [ROADMAP.md](ROADMAP.md) 勾选，笔记和本页都不复制状态，避免多处漂移。
- **边界清晰**：概念卡片（是什么/为什么）进 concepts；跟课程章节走的完整笔记进 course；需要读代码、做实验的深入探究进 deep-dive。各板块 README 里写了具体规则。
