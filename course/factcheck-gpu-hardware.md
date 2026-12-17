# 课件 GPU 硬件规格数字 · 一手资料核对报告

- 核对对象：`chapter-3-gpu-intro.html`、`chapter-4-kv-cache.html`、`chapter-5-benchmark.html`（本报告只读课件，未做任何修改）
- 核对时间：2026-12-17
- 核对方式：先从课件 grep 出数字原文（含行号），再用 curl 直接抓取 NVIDIA 官方一手 PDF / 产品页 / 拆解博客，逐条比对。**未使用 web_search**。

## 术语速查（首次出现均展开）

| 缩写 | 英文全称 | 白话解释 |
|---|---|---|
| die | — | 裸片，未封装的硅芯片本体 |
| GPC | Graphics Processing Cluster | 图形处理簇，GPU 芯片内最大的分区单位 |
| TPC | Texture Processing Cluster | 纹理处理簇，GPC 下面一级的分组 |
| SM | Streaming Multiprocessor | 流式多处理器，GPU 独立调度的基本单元 |
| HBM / HBM2e | High Bandwidth Memory（第二代增强版） | 高带宽显存：多层 DRAM（动态随机存储器）堆叠的显存颗粒 |
| NVLink | NVIDIA 私有 GPU 互连总线 | NVIDIA 设计的 GPU↔GPU 高速链路 |
| PCIe | Peripheral Component Interconnect Express | 主机 CPU/内存与外设（含显卡）之间的高速串行扩展总线 |
| TFLOPS / TOPS | Tera Floating-point / Tera Operations Per Second | 每秒万亿次浮点运算 / 每秒万亿次运算（后者常指整数） |
| FP64 / TF32 / FP16 / BF16 / INT8 | — | 64 位双精度浮点 / Tensor 内部 32 位格式（8 位指数+10 位尾数）/ 半精度 / brain-float 半精度 / 8 位整数 |
| PCB | Printed Circuit Board | 印刷电路板（显卡的板卡本体） |
| TDP | Thermal Design Power | 热设计功耗 |

## 0. 结论摘要

| # | 核对项 | 判定 |
|---|---|---|
| 1 | GA100：542 亿晶体管、826 mm²、台积电 7nm | **一致**（白皮书原文直接证实）。附带定性语“当时世界上最大的 7nm 芯片”在所抓一手源中未出现 → **未能一手验证**（定性说法，非数字） |
| 2 | A100 = 7 GPC / 54 TPC / 108 SM；“满配 GA100 = 8 GPC / 128 SM”及屏蔽推算 | **一致**（白皮书 + arXiv 2405.11425 双源证实，含“7 或 8 个 TPC/GPC 以提高良率”的降级说法） |
| 3 | “NVLink 第三代：每卡 12 条链路、双向合计 600 GB/s” | **该说法未在三个课件中出现**（课件只写“三组 NVLink 桥接口”，没有 12 条 / 600 GB/s 字样）→ 无课件表述可判。一手源本身：白皮书证实“每卡 12 条链路、合计 600 GB/s” |
| 4 | HBM2e 带宽：40GB 版 1.555 TB/s（课件写约 1.6）、80GB 版 1935 / ~2000 GB/s | **一致**（白皮书 1555 GB/s；数据手册与官网页 1935 GB/s（PCIe）/ 2039 GB/s（SXM），课件“≈2 TB/s”为口径取整且已注明 1935 标称值） |
| 5 | A100 FP16/BF16 稠密 312 TFLOPS、TF32 156、FP64 19.5、INT8 624 TOPS、稀疏 ×2 | **大体一致，一处口径瑕疵（轻微不一致）**：1417 行把 19.5 TFLOPS 说成“FP64 稠密算力”，未注明是 **FP64 Tensor Core** 数值；数据手册/官网的非 Tensor FP64 是 **9.7 TFLOPS** |
| 6 | “三组 NVLink 桥”（第 3 章 04 节 PCB 段落） vs Stas Bekman 拆解博客 | **课件说法与官方产品简介一致**（PB-10577 原文“three NVIDIA NVLink bridges”；照片目验 3 组连接器）。但 lead 提示的博客原文“three pairs of NVLink bridges”**在所抓取的博客页面全文（含评论区）中不存在** → 该引用句未能一手验证 |
| 7 | PCIe 4.0 x16 单向 ~32 GB/s / 双向 ~64 GB/s | **该数字未出现在课件中**（课件只写“PCIe 4.0 x16”，无带宽数）→ 无课件表述可判。一手源本身：白皮书 31.5 GB/s/方向，数据手册“PCIe 4.0：64GB/s” |

**不一致项（1 条，轻微）**：第 5 项中 FP64 口径（详见 §3.5）。
**未能一手验证项（3 条）**：①“当时世界上最大的 7nm 芯片”（定性说法）；②博客“three pairs of NVLink bridges”引句（现页面无此句）；③“5 个 HBM2e 堆栈 = 80GB”的 80GB 堆栈数（见 §3.4 附注）。其余全部一致或已标注口径。

---

## 1. 一手资料获取情况

| 源 | URL | 获取结果 |
|---|---|---|
| NVIDIA Ampere 架构白皮书（PDF，82 页） | https://images.nvidia.com/aem-dam/en-zz/Solutions/data-center/nvidia-ampere-architecture-whitepaper.pdf | ✅ 抓取成功（7.98 MB），pypdf 提取文本 12.9 万字符 |
| NVIDIA A100 数据手册（中文版，PDF） | https://images.nvidia.cn/aem-dam/en-zz/Solutions/data-center/a100/nvidia-a100-datasheet-nvidia-a4-2188504-r5-zhCN.pdf | ✅ 抓取成功（1.33 MB，r5、2022 年 5 月版），文本提取成功 |
| NVIDIA A100 80GB PCIe 产品简介（PDF） | https://www.nvidia.com/content/dam/en-zz/Solutions/Data-Center/a100/pdf/PB-10577-001_v02.pdf | ✅ 抓取成功（0.4 MB，20 页）。注意：文件页眉显示文档实际版本为 **PB-10577-001_v03**（NVIDIA 在同一 URL 更新了文件） |
| NVIDIA A100 官网产品页 | https://www.nvidia.com/en-us/data-center/a100/ | ✅ 抓取成功，含 80GB 规格表（与数据手册一致） |
| Stas Bekman A100 80GB PCIe 拆解博客 | https://stasosphere.com/entrepreneur-being/262-getting-nvidia-a100-80gb-pcie-to-work-on-a-consumer-motherboard-with-custom-water-cooling/ | ✅ 抓取成功（全文+评论区）。⚠️ 全文不含 “NVLink” 一词；关键 PCB 照片另行下载：https://stasosphere.com/entrepreneur-being/wp-content/uploads/2022/04/a100-80gb-pcb-1025x2048.jpg |
| arXiv 2405.11425（ar5iv 镜像，“Enabling full-speed random access to the entire memory on the A100 GPU”） | https://ar5iv.labs.arxiv.org/html/2405.11425 | ✅ 抓取成功（短页面，含 GPC/TPC/SM 良率降级描述） |

> 数据手册中文版只列 80GB（SXM/PCIe）两列；40GB 版数值取自白皮书的 V100/V100S/A100 对比表。

## 2. 课件原文摘录（文件 + 行号）

`chapter-4-kv-cache.html` 与 `chapter-5-benchmark.html` **不含任何 A100 硬件规格数字**（grep “A100” 计数为 0；带宽/算力仅出现定性说法，如 ch4:1312 “PCIe……带宽低一个量级左右”、ch4:1428、ch5:1784/1851/1876/2493 只谈 NVLink/RDMA 概念），故以下原文全部出自 `chapter-3-gpu-intro.html`。

| 行号 | 课件原文（节选） |
|---|---|
| 898–900 | 首屏芯片透视卡：`GPC ×7`、`TPC ×54`、`SM ×108` |
| 961 | “涉及 Roofline 时沿用第 2 章的 **A100 40GB（312 TFLOP/s、1.6 TB/s、拐点≈195）**口径以便对照” |
| 1133–1134 | “A100 属于 NVIDIA 2020 年发布的第八代架构 Ampere（安培）：**7nm 工艺、542 亿晶体管**，是**当时世界上最大的 7nm 芯片**” |
| 1246–1247 | 04 节 PCB 段：“本卡为 PCIe 4.0 x16）接口；**上沿三组 NVLink** ……桥接接口用于多卡并联” |
| 1261 | 图 3-3 题注（图源 Stas Bekman 2022 拆机照）：“下沿 PCIe 金手指、**上沿三组 NVLink 桥接口**” |
| 1277 | “**GA100** 是这块芯片的物理设计：**542 亿个晶体管、7nm 工艺**……**裸片面积 826mm²**” |
| 1280 | “配套显存：**5 个 HBM2e 堆栈 = 80GB**（原文标注为 HBM2，按产品规格即 HBM2e）” |
| 1289 | “完整 GA100 设计有 **8 个 GPC**，A100 产品启用 **7 个**” |
| 1294 / 1301 | “TPC ×54（每 GPC 7 或 8 个）”；“SM ×108（每 TPC 2 个）” |
| 1311–1313 | “每个 SM 有 64 个 FP32 CUDA 核心……4 个第三代 Tensor Core”；“108 × 64 = 6,912……108 × 4 = 432” |
| 1324–1327 | “完整 GA100 设计是 **8 GPC / 128 SM**……NVIDIA 会屏蔽（禁用）有问题的部分再降级出售：A100 PCIe 80GB 正是**屏蔽了 1 个 GPC 和另外 2 个 TPC** 后的产物——8×16 的完整设计因此落到 108 个 SM”（自注数据出自 A100 白皮书） |
| 1417 | “FP64（双精度）：科学计算用，**A100 稠密算力 19.5 TFLOPS**” |
| 1448 / 1456–1459 | 吞吐表（标题“**A100 Tensor Core 吞吐表**：稠密 vs 稀疏”）：INT8 `624 TOPS / 1248 TOPS`；FP16/BF16 `312 / 624 TFLOPS`；TF32 `156 / 312 TFLOPS`；FP64 `19.5 TFLOPS /（不支持稀疏）`（自注数据出自 A100 数据手册中文版） |
| 1643 | “HBM 显存（80GB，**约 2TB/s**）” |
| 1711–1712 | “80 GB（A100 80GB PCIe，**5 个 HBM2e 堆栈**）”；“≈2 TB/s 带宽（A100 80GB PCIe **标称约 1935 GB/s**，出自 A100 数据手册）” |
| 1770 | “A100 40GB 口径；80GB PCIe 版带宽约 1.935 TB/s，拐点 ≈ 312 ÷ 1.935 ≈ 161” |
| 1932（知识树） | “HBM 显存 80GB · ≈2TB/s”；“NVLink 桥……（板边那三条）” |
| 2390 | 复习卡：“芯片分拣：542 亿晶体管难以 100% 良率，NVIDIA 屏蔽有缺陷的 1 个 GPC 和 2 个 TPC，降级出售” |

## 3. 逐条判定

### 3.1 GA100：542 亿晶体管 / 826 mm² / 台积电 7nm —— **一致**

白皮书原文（PDF 提取文本，§“NVIDIA A100 GPU”）：

> “Fabricated on TSMC's 7nm N7 manufacturing process, the NVIDIA Ampere architecture-based GA100 GPU that powers A100 includes **54.2 billion transistors** with a **die size of 826 mm2**.”

规格对比表亦列：Transistors “**54.2 billion**”、GPU Die Size “**826 mm²**”、TSMC Manufacturing Process “**7 nm N7**”。

课件 1133、1277 行数字与之逐位一致（54.2 billion = 542 亿；826 mm²；7nm = 台积电 N7 工艺）。

⚠️ 附注：课件 1134 行“**当时世界上最大的 7nm 芯片**”为定性说法，白皮书及本次所抓各源均无此原句（未能在给定一手源中确认；数字本身无矛盾——542 亿晶体管远超同期 7nm 消费级芯片），列为“未能一手验证”的定性表述。

### 3.2 A100 = 7 GPC / 54 TPC / 108 SM；满配 8 GPC / 128 SM 与屏蔽推算 —— **一致**

白皮书原文（GA100 结构小节）：

> “**8 GPCs, 8 TPCs/GPC, 2 SMs/TPC, 16 SMs/GPC, 128 SMs per full GPU**”（满配）
> “**7 GPCs, 7 or 8 TPCs/GPC, 2 SMs/TPC, up to 16 SMs/GPC, 108 SMs**”（A100 产品）
> 规格表：TPCs “… **54**”（A100 列）

arXiv 2405.11425（https://ar5iv.labs.arxiv.org/html/2405.11425 ）进一步直接证实“屏蔽降级”逻辑：

> “… divided into **8 GPCs** (graphics processing clusters), each of which has **8 TPCs** …, each of which has **2 SMs**…. **In order to increase yield (by accepting slightly defective chips), only 7 GPCs are made available, each of which has 7 or 8 available TPCs, for a promised total of 108 SMs overall.**”

课件 1289/1294/1301/1324–1327 行及首屏卡、知识树的“7 GPC / 54 TPC / 108 SM”“满配 8 GPC / 128 SM”逐字吻合；“屏蔽 1 个 GPC 和另外 2 个 TPC”的算术自洽：满配 8×8=64 TPC（128 SM）→ 去掉 1 个整 GPC（8 TPC，16 SM）→ 剩 7 GPC 再减 2 TPC → 54 TPC / 108 SM（5 个 GPC 满编 8 TPC + 2 个 GPC 各 7 TPC = 54），与“7 or 8 TPCs/GPC”完全一致。

### 3.3 NVLink 第三代：每卡 12 条链路、双向合计 600 GB/s —— **课件无此说法（不适用）**；一手源本身证实

三个课件 grep 均无“12 条”“600 GB/s”“十二”等 NVLink 链路数/带宽表述（课件只说“三组 NVLink 桥接口”，见 3.6）。**待核对的说法在课件里不存在，不构成不一致。**

一手源核对（留档备查）——白皮书原文：

> “**Third-generation NVLink** has a data rate of 50 Gbit/sec per signal pair… A single A100 NVLink provides **25 GB/second bandwidth in each direction**… The total number of links is increased to **twelve** in A100, versus 6 in V100, yielding **600 GB/sec total bandwidth** versus 300 GB/sec for V100.”

注意口径：白皮书的“每卡 12 条 / 600 GB/s”描述的是 A100 GPU（SXM 全量引出）；PCIe 卡形态的对外桥接带宽见下节产品简介。

### 3.4 HBM2e 带宽：40GB ≈1.555 TB/s、80GB ≈1.935–2.0 TB/s —— **一致**

白皮书（40GB 版）：

> “HBM2 memory with a class-leading **1555 GB/sec** of memory bandwidth – a 73% increase …”；规格表 Memory Bandwidth：“**1555 GB/sec**”（A100 列）

A100 数据手册中文版（80GB 规格表）：

> “GPU 显存：**80GB HBM2e** …… GPU 显存带宽：**1935GB/s**（80GB PCIe）／ **2039GB/s**（80GB SXM）”；正文：“凭借 80GB 的高带宽显存（HBM2e），A100 提供**超过 2TB/s** 的超快 GPU 显存带宽”（此营销口径对应 SXM 的 2039）

官网产品页规格表同值：`GPU Memory Bandwidth 1,935 GB/s | 2,039 GB/s`。

课件对应：1712 行“80GB PCIe 标称约 1935 GB/s，出自 A100 数据手册”**逐值一致**；1770 行“约 1.935 TB/s、拐点≈312÷1.935≈161”**一致**（161.2 取整）；961/1841 行沿用第 2 章“A100 40GB 1.6 TB/s、拐点≈195”**为 1555 GB/s 的四舍五入口径**（312÷1.6=195 成立），且课件已声明这是刻意统一口径；1643/1711 行“≈2 TB/s”为 1935 的近似，且同卡片已注明 1935 标称值——**判定一致（口径已标注）**。

⚠️ 附注：1280/1711 行“**5 个 HBM2e 堆栈** = 80GB”——白皮书证实 **A100（40GB 语境）启用 5 个堆栈**（满配 GA100 为 6 stacks：“● 6 HBM2 stacks… / ● 5 HBM2 stacks, 10 512-bit Memory Controllers”），但白皮书与 r5 数据手册均未明写 80GB 版 = 5 个 HBM2e 堆栈（80GB÷16GB/堆栈=5 是合理推算，NVIDIA 80GB 新闻稿亦有此说，本次未抓）。此项列为**未能一手验证（就 80GB 堆栈数而言）**。

### 3.5 A100 PCIe 80GB 算力：FP16/BF16 312、TF32 156、FP64 19.5、INT8 624、稀疏 ×2 —— **大体一致；1 处 FP64 口径瑕疵（轻微不一致）**

数据手册中文版（A100 80GB PCIe 列）原文：

> “FP64 **9.7 TFLOPS** / FP64 Tensor Core **19.5 TFLOPS** / FP32 19.5 TFLOPS / Tensor Float 32（TF32） **156 TFLOPS | 312 TFLOPS\*** / BFLOAT16 Tensor Core **312 TFLOPS | 624 TFLOPS\*** / FP16 Tensor Core **312 TFLOPS | 624 TFLOPS\*** / INT8 Tensor Core **624 TOPS | 1248 TOPS\***”（注：`*` = 采用稀疏技术）

官网产品页同表：`FP64 Tensor Core 19.5 TFLOPS … FP64（非 Tensor 行）9.7 TFLOPS（SXM/PCIe 同）`。白皮书亦注明 “The A100 … with 108 SMs delivers a peak **FP64** throughput of … ”（Tensor 口径 19.5）及表内 “Peak FP64 TFLOPS (**non-Tensor**) … **9.7**”。

逐行判定课件：

- 1456 行 INT8 `624 TOPS / 1248 TOPS`：**一致**。
- 1457 行 FP16/BF16 `312 / 624 TFLOPS`：**一致**。
- 1458 行 TF32 `156 / 312 TFLOPS`：**一致**。
- 1459 行 FP64 `19.5 TFLOPS /（不支持稀疏）`：所在表格标题为“**A100 Tensor Core 吞吐表**”，19.5 对应 FP64 Tensor Core 行、且 FP64 无稀疏值（数据手册该格确为破折号，无 2× 值）——**在表格语境下一致**。
- 1417 行 “**FP64（双精度）：科学计算用，A100 稠密算力 19.5 TFLOPS**”——此处是精度科普卡片、非 Tensor 表格语境，未注明 19.5 是 **FP64 Tensor Core** 数值；按数据手册，普通 FP64（非 Tensor）为 **9.7 TFLOPS**。**判定：轻微不一致（口径缺注）**。建议改为“FP64 Tensor Core 19.5 TFLOPS（非 Tensor FP64 为 9.7 TFLOPS）”。
- “稀疏 ×2”说法（1437/2186 行、1459 行 FP64 不支持稀疏）：与数据手册 `| …*（采用稀疏技术）` 双值结构及白皮书“Effective TOPS/TFLOPS using the new Sparsity Feature”一致；白皮书注明稀疏加速适用于 TF32/BF16/FP16/INT8 Tensor 列——**一致**。

### 3.6 “三组 NVLink 桥”说法 vs 拆解博客 —— **课件说法与官方一手资料一致；lead 给出的博客引句未能一手验证**

课件表述（第 3 章 04 节 PCB 段落及图注）：1246–1247 行“**上沿三组** NVLink ……桥接接口”；1261 行图 3-3 题注“上沿**三组** NVLink 桥接口”；1932 行知识树“NVLink 桥……（板边**那三条**）”。即课件**没有**“8 条 NVLink 链路”之类的说法，只有“三组桥”。

官方一手证据（A100 80GB PCIe 产品简介 PB-10577，https://www.nvidia.com/content/dam/en-zz/Solutions/Data-Center/a100/pdf/PB-10577-001_v02.pdf ）原文：

> “NVIDIA A100 80GB PCIe cards use **three NVIDIA® NVLink® bridges** … to deliver **600 GB/s** bandwidth or 10x the bandwidth of PCIe Gen4 …”
> 表 5（A100 80GB PCIe Card NVLink Speed and Bandwidth）：“Total NVLink bridges supported by NVIDIA A100 80GB **3** / Total NVLink Rx and Tx lanes supported **96** / Data rate per NVLink lane (each direction) **50 Gbps** / Total maximum NVLink bandwidth **600 Gbytes per second**”

即：PCIe 卡以 3 条桥接器引出全部 12 条链路（96 lanes ÷ 每链路 8 lanes(双向) = 12，与白皮书 12 links、25 GB/s/方向 ×2×12=600 GB/s 自洽），合计 600 GB/s。课件“三组”与官方文档**一致**。

博客核对：已抓取 Stas Bekman 原文页面全文（含全部段落与评论区，2026-12-17 版）——**页面中不存在 “NVLink” 一词**，也无 “three pairs of NVLink bridges” 句子（lead 提示的这句引文在现页面上找不到；图片 alt 属性也均为空）。→ “博客文字原句”这一条**未能一手验证**。
作为替代的视觉一手证据：直接查看课程图 3-3 的源照片（a100-80gb-pcb-1025x2048.jpg，即 Stas Bekman 拆机照）：板边一侧可数出 **6 段金手指、两两成对（每对中间一个防呆缺口，对与对之间有固定螺孔分隔）＝ 3 组桥接接口位置**，与“三组 NVLink 桥”及产品简介“three bridges”**吻合**。![A100 80GB PCIe PCB 板边三组 NVLink 桥接口](</tmp/fcheck/a100-80gb-pcb.jpg>)

数据手册中文版亦佐证 PCIe 形态的 NVLink 用途：“互连技术：**搭载 2 个 GPU 的 NVIDIA NVLink 桥接器：600GB/s\*\***……\*\* PCIe GPU 通过 NVLink 桥接器可桥接多达两个 GPU”。

### 3.7 PCIe 4.0 x16 单向 ~32 GB/s / 双向 ~64 GB/s —— **课件未出现该数字（不适用）**；一手源本身证实

三个课件 grep “32 GB/64 GB/31.5” 等带宽数均无命中；课件仅写“PCIe 4.0 x16”接口（1246、1334、1805、1996 行）与定性对比（ch4:1312 “带宽低一个量级左右”——按官方数值 600 vs 64 GB/s ≈ 9.4 倍，该定性说法成立）。**无待核对数字。**

一手源（留档）——白皮书原文：

> “The A100 GPU supports PCI Express Gen 4 (PCIe Gen 4) which provides **31.5 GB/sec** of bandwidth **per direction** for x16 connections, double the bandwidth of PCIe 3.0/3.”

数据手册中文版规格表：“**PCIe 4.0 ：64GB/s**”。即“单向约 31.5≈32 GB/s、双向约 64 GB/s”与一手资料一致，未来若课件引用可按此口径。

## 4. 汇总

### 4.1 不一致项（1 条，轻微）

1. **chapter-3-gpu-intro.html:1417 “FP64……A100 稠密算力 19.5 TFLOPS”未注明 Tensor 口径**。正确值：FP64 Tensor Core = 19.5 TFLOPS，非 Tensor FP64 = 9.7 TFLOPS。出处：A100 数据手册中文版规格表（“FP64 9.7 TFLOPS / FP64 Tensor Core 19.5 TFLOPS”，https://images.nvidia.cn/aem-dam/en-zz/Solutions/data-center/a100/nvidia-a100-datasheet-nvidia-a4-2188504-r5-zhCN.pdf ）；官网产品页同表。同文件 1459 行因处于“Tensor Core 吞吐表”语境，可视为一致，但建议行内补“Tensor”二字以免混读。

### 4.2 未能一手验证项（3 条）

1. **“（A100 是）当时世界上最大的 7nm 芯片”**（chapter-3:1134）——定性说法，白皮书/数据手册/产品简介/官网页均无此原句；数字（542 亿/826 mm²/7nm）本身已验证一致。
2. **“three pairs of NVLink bridges”博客引句**——现抓取的 Stas Bekman 博客页面（含评论区）全文不含该句，亦不含 “NVLink” 一词；课件的“三组桥”说法改由 NVIDIA 产品简介原文与源照片目验证实。
3. **“5 个 HBM2e 堆栈 = 80GB”的 80GB 堆栈数**（chapter-3:1280/1711）——白皮书证实 A100 启用 5 个 HBM2 堆栈（40GB 语境，满配 6 个），r5 数据手册与官网页未写 80GB 版堆栈数；80GB=5×16GB 为合理推算，未见本次一手源明文。

### 4.3 一致项（其余全部）

542 亿晶体管、826 mm²、台积电 7nm（N7）；7 GPC / 54 TPC / 108 SM、满配 8 GPC / 128 SM、屏蔽 1 GPC+2 TPC 推算；108×64=6912、108×4=432；40GB 版 1.6 TB/s（≈1555 GB/s，已标口径）与拐点 195；80GB PCIe 1935 GB/s 与 ≈2 TB/s、拐点≈161；FP16/BF16 312|624、TF32 156|312、INT8 624|1248 TOPS、FP64 Tensor 19.5（表内）、稀疏 ×2 前提说明；“上沿三组 NVLink 桥”；“PCIe 带宽比 NVLink 低一个量级左右”（64 vs 600 GB/s）。

## 5. 方法与局限

- 课件为只读核对，未改动任何 HTML。本报告是本次唯一写入的文件。
- PDF 提取用 pypdf（安装于 /tmp/pdfkit，不污染环境）；提取文本存 /tmp/fcheck/*.txt 备查。
- web_search 全程未使用；全部结论基于上表 §1 所列直接抓取的 URL 原文。
- 数据手册中文版仅覆盖 80GB 两形态；40GB 数值一律以白皮书为准。
- 课件中“示意/构造数据”（如 Roofline 演示格子里的数、L2“约 5 TB/s（业界推算的示意值）”、各层延迟周期数）课件本身已标注示意属性，不在硬件规格核对之列。
- **行号时效说明**：本报告行号以核对开始时段（2026-12-17 14:31–14:45）读到的 `chapter-3-gpu-intro.html` 为准。写报告期间该章文件在别处被并发编辑（本人未改动任何课件），所引句子文本仍在原处，但行号整体后移约 5–6 行（如“上沿三组 NVLink”1246→1251、“FP64……19.5 TFLOPS”1417→1422、“标称约 1935 GB/s”1712→1717）。复核时请以引文文本定位。
