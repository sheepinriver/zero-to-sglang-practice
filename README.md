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

## 组织原则

- **按知识域归档，不按日期**：一篇笔记放哪个目录，取决于它讲的是什么，而不是它哪天写的——一年后依然找得到。
- **进度只在一处维护**：只在 [ROADMAP.md](ROADMAP.md) 勾选，笔记和本页都不复制状态，避免多处漂移。
- **边界清晰**：概念卡片（是什么/为什么）进 concepts；跟课程章节走的完整笔记进 course；需要读代码、做实验的深入探究进 deep-dive。各板块 README 里写了具体规则。

## 目录结构

```
zero-to-sglang-practice/
├── README.md            # 本页：定位与板块导航
├── ROADMAP.md           # 唯一进度维护处（活文档）
├── environment/         # 环境搭建与服务运维
├── concepts/            # 可复用的概念卡片
├── course/              # DataWhale 课程章节笔记
├── deep-dive/           # 自选深入：源码、论文、专题
├── scripts/             # 可复用脚本
└── resources.md         # 外部资源索引
```
