# pyproject.toml 替换与 uv 安装命令拆解

> 概念笔记 · 2026-12-14

Mac 源码安装里有两条命令容易困惑：

```bash
rm -f python/pyproject.toml && mv python/pyproject_other.toml python/pyproject.toml
uv pip install -e "python[all_mps]"
```

它们做的是同一件事：**先把依赖清单换成 Mac 版，再按这份清单安装**。

## pyproject.toml 是什么

Python 项目的"依赖清单 / 配置文件"，记录这个项目依赖哪些库、有哪些可选依赖组。安装工具只认 `pyproject.toml` 这个固定文件名。

SGLang 仓库里：

- `python/pyproject.toml`：默认清单，面向 NVIDIA + CUDA（含 flashinfer、CUDA kernel）
- `python/pyproject_other.toml`：备用清单，面向 Mac / AMD / Intel 等其他平台

## 第一条命令：换清单

```bash
rm -f python/pyproject.toml        # 删掉默认 CUDA 版（-f：不存在也不报错）
mv python/pyproject_other.toml python/pyproject.toml   # Mac 版改名为固定文件名
```

- 只改配置文件本身，不装任何东西。
- 操作的是你本地 clone 的副本，不影响官方仓库，放心执行。
- 之后重新 clone 新源码时，这步要再做一遍。

为什么必须换：M1 没有 CUDA，按默认清单装会去装 CUDA 库，要么直接报错，要么装完也跑不起来。

## 第二条命令：安装

`uv pip install -e "python[all_mps]"` 拆成四块：

| 片段 | 含义 |
| --- | --- |
| `uv pip install` | 用 uv 这个更快的包管理器执行安装 |
| `-e` | editable 可编辑安装：源码改动即时生效，不用反复重装 |
| `python` | 安装仓库里的 `python` 子目录这个包 |
| `[all_mps]` | 启用 all_mps 可选依赖组，即 MLX / MPS 的 Mac 运行库 |

`[xxx]` 是 Python 的"可选依赖组"语法：基础包之外再额外装一组依赖。

## 一句话总结

把给 NVIDIA 显卡用的安装包，改造成 M1 Mac 能用的版本再安装。不换清单的话，后续启动必然踩 CUDA 的坑。
