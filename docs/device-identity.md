# EW-V2800H 到底是什么版本

## 先说结论

用户已经确认自己的机器是 **`EW-V2800H`**；早先写的 `EW-2800H` 少了 `V`。公开资料对应的是中国市场 **`EW-V2800H（英汉版）`**。

`EW-V2800H` 不是日本国内常见的 `XD-*` 命名。它是中国市场的英汉/学习型配置，因此目前不能给出一个“日本国内完全同款”的销售型号。更准确的说法是：它属于老 Casio Ex-Word / Dataplus 家族，可能和其他市场的 Dataplus 3 共用硬件平台或软件代际，但词典内容、区域设置、键盘印刷和固件可能不同。

“在日本是什么版本”最可靠的答案不是猜一个 `XD-*` 型号，而是取得本机的 `Model`、`BIOS Ver` 和 USB 描述符，再与社区读到的平台字符串比较。

## 用户已经证明的能力

用户报告以前编译过本地这些 repo 的源码，并成功向这台 `EW-V2800H` 传输 TXT 等文件。这是当前最有价值的本机事实：

- 它比“某台日本 XD 型号理论上兼容”更强，直接证明这台机器存在可用过的主机侧通信与文本传输路径；
- 它说明不应因当前源码副本在新 macOS 上编译失败，就推断这台机器不支持；
- 它仍不等于已经证明可以在机器上运行任意自制可执行程序；
- 它也不能替代 `Model` / `BIOS Ver`，因为“能传 TXT”与“精确对应哪个日本销售型号”是两个问题。

## 公开资料能确认什么

ZOL 的 `EW-V2800H（英汉版）` 参数页给出：

| 项目 | 页面数据 |
| --- | --- |
| 屏幕 | 5 英寸背光液晶，480 x 320 |
| 内存 | 10 MB（第三方页面数据，不能据此判断总 Flash 容量） |
| 电池 | AAA 电池 |
| 接口 | USB 1.1 |
| 尺寸 | 144.5 x 99 x 14.7 mm |
| 重量 | 250 g |
| 存储 | SD 卡 |
| 输入 | 键盘、拼音、手写 |
| 市场定位 | 英汉版，含牛津、柯林斯、汉英和考试词汇等内容 |

这些参数只能说明它是 2009 年前后那一代的中国市场机型，不能单独证明内部硬件编号。

## Dataplus 3 的社区证据

博客评论和本地 `libexword/models.txt` 给出的 Dataplus 3 例子是：

| 日本型号 | 社区读到的 Model | 子型号 | USB ID |
| --- | --- | --- | --- |
| XD-GW9600 | `gy131,ON,0101` | `gy392` | `07cf:6101` |
| XD-SW4800 | `gy131,ON,0101` | `gy350` | `07cf:6101` |

评论者还根据 ROM 备份把 Dataplus 3 归到 `CASIO PVOS 400`，Dataplus 4 归到 `PVOS 500`，Dataplus 5 归到 `PVOS 600`。这属于社区逆向结论，不是 Casio 官方代际表。

`libexword` 的模型表里没有 `EW-V2800H`，所以不能把 `XD-SW4800 = EW-V2800H` 写成事实。两者可能有共同平台，也可能只有部分协议相同。

### 2026-12-31 补充：`L338` 与 `L3xx` 的对应关系

`dictscript/dictscript` 的用户贡献型号表和 `libexword 2.0-dev` 的 `models.txt` 给出了更完整的扩展型号（extended model）分布：

| 代际 | 子型号示例 | 扩展型号示例 |
| --- | --- | --- |
| Dataplus 2 | `gy271` / `gy274` / `gy276` / `gy282` | `L271`（XD-ST4800） |
| Dataplus 3 | `gy331`（EW-H6000）/ `gy350`（XD-SW4800）/ `gy351`（XD-SW2500）/ `gy352`（XD-SW9400）/ `gy355`（XD-SW6400）/ `gy392`（XD-GW9600） | `L350` / `L351` / `L352` / `L355` / `L392` |
| Dataplus 4 | `gy808` / `gy809` / `gy820` / `gy823` / `gy830` / `gy836` / `gy850` / … | `L808` / `L809` / `L820` / … |

本机 `MODEL NO.: L338` 落在 `L3xx` 区间，子型号 `gy328` 紧邻 DP3 的 `gy331` / `gy350`；再加上 2007-12 的固件时间和 480×320 的屏幕规格，可以比较有把握地说：**它属于 DATAPLUS 3 世代、SH3 平台的中国市场变体**。

但仍不能写成“就是 XD-SW4800 同款”：

- `EW-V2800H` / `gy328` / `L338` 不在 `libexword 2.0-dev` 的 `models.txt`；
- `dictscript` 的型号表里 `EW-V2800H` 一行的 Generation / Model / Sub-model / Extended-model 全是空的；
- 本机型号串是 `gy131,ON,0100`，XD-SW4800 / 6400 / 9400 是 `gy131,ON,0101`；
- 外壳模具和屏幕相同，不代表固件、键盘矩阵、寄存器、词典资源可以互换。

因此，`EW-V2800H` 与日本 `XD-SW` 系列是“同代、很可能同平台”，而不是“已确认的一对一兼容型号”。相关 homebrew 兼容性见 [source-github-homebrew.md](source-github-homebrew.md)。

### PC Watch 2007 年报道的规格对照

PC Watch 2007-02-05 对 `XD-SW6400` 的评测和 2007-01-22 的 13 款新机发布稿给出了日本这一代的具体规格，摘要见 [source-pcwatch-2007.md](source-pcwatch-2007.md)：

| 项目 | XD-SW6400（2007-01-26） | EW-V2800H（ZOL） | XD-ST6300（2006-08-30，对比） |
| --- | --- | --- | --- |
| 社区代际 | Dataplus 3（`gy355` / `L355`） | 推断 Dataplus 3（`gy328` / `L338`） | Dataplus 2（`gy271` / `L271`） |
| 屏幕 | 5 型单色 480×320，背光 | 5 英寸背光 480×320 | 5 型单色 480×320，背光 |
| 内置内存 | 50 MB | 10 MB | 20 MB |
| 尺寸 | 144.5×101.3×17.2 mm | 144.5×99×14.7 mm | 144.5×99.0×20.1 mm |
| 重量 | 约 285 g（含电池） | 250 g | 约 250 g（含电池） |

这张表说明：

- 2007 年日本 13 款新机（含 XD-SW6400）的共同规格是 **50MB 内置内存**；`EW-V2800H` 的 10MB 说明它不是日本这 13 款中的任何一款。
- `EW-V2800H` 的宽度/深度和重量更接近前代 `XD-ST6300`，但厚度更薄（14.7mm vs 20.1mm）、内存更少（10MB vs 20MB）；它不是 `XD-SW6400` 的同模具换壳版。
- 之前“`EW-V2800H` 的 144.5×99×14.7mm 完全对应 XD-SW6400”的说法把 `EW-V2800H` 自己的尺寸当成了 XD-SW6400 的尺寸；PC Watch 明确给出 XD-SW6400 是 144.5×101.3×17.2mm、约 285g。
- 这仍不改变“同属 2007 年 DP3 技术代际”的判断：480×320 单色背光、2×7 号电池、SD/USB、手写输入这些特征与 XD-SW 世代一致，`L338` / `gy328` 也落在 DP3 区间；但它更像是**中国市场的独立配置/成本变体**，而不是日本某款 XD-SW 的同款。

注意：`EW-V2800H` 这一列来自 ZOL 第三方参数页，不是 Casio 官方规格书；`XD-SW6400` / `XD-ST6300` 两列来自 PC Watch 的实机评测/发布稿。

## 怎样确定“日本是什么版本”

不要先看外壳名字，先收集内部指纹：

1. 机身标签的完整型号：`EW-2800H` 还是 `EW-V2800H`。
2. 诊断界面 `VERSION` 画面的 `MODEL NO.` 与 `OS` / `APL` / `DATA1` 版本；以及三键启动弹出窗口的 `Model` 和 `BIOS Ver`（如果出现）。
3. USB 描述符里的 Vendor ID、Product ID 和 Product String。
4. 如果 `libexword` 能连接，读取 `model` 命令返回的 Model / Sub-model / Extended。
5. 屏幕、按键和固件菜单的语言、顺序。

把这些信息和 `libexword/models.txt` 中的 `gy131,ON,0101`、`gy350`、`gy808` 等字符串比较，比用销售型号猜更可靠。

## 本机记录

当前已知与待记录字段如下：

| 字段 | 本机值 |
| --- | --- |
| 机身完整型号 | `EW-V2800H`（用户确认） |
| 诊断 VERSION 画面 `MODEL NO.` | `L338`（用户此前进入时拍摄，见下图） |
| 诊断 VERSION 画面 `FUNC-KEY` / `SND` | `NONE` / `USE` |
| OS Ver | `01.00`，`2007/12/19 14:44` |
| APL Ver | `01.00`，`2007/12/20 21:20` |
| DATA1 Ver | `01.00`，`2007/12/20 21:23` |
| DATA2 / DATA3 Ver | 空（`--.--`） |
| TEST MENU 三键启动弹窗的 Model | `L338`（照片见下文；弹窗字段名为 `MODEL`，与 VERSION 画面一致） |
| BIOS Ver | 未单独显示：三键启动弹窗只显示 `MODEL` / `OS Ver.` / `APL Ver.`，没有 `BIOS Ver` 字段 |
| USB Vendor ID | `07cf`（`CASIO`） |
| USB Product ID | `6101` |
| USB Product String | `CESG502` |
| libexword Model | `gy131,ON,0100` |
| libexword Sub-model | `gy328` |
| libexword Capabilities | `SW` |
| 是否进入过 SERVICE MENU | 待记录 |
| 是否曾成功编译 repo 并传输 TXT | 是；2026-12-31 已用 `build/exword` 向 `\_INTERNAL_00\ubk.txt` 成功上传，见 [transfer-2026-12-31.md](transfer-2026-12-31.md) |

### 诊断 VERSION 画面照片

用户提供了此前进入诊断界面时拍摄的照片，归档为 `docs/assets/ew-v2800h-version-screen.png`（SHA-256 `09b130612fab6b40b25f8ba2ad6214e657066eb1c57783b66cbea61ad93666da`）。

![EW-V2800H 诊断 VERSION 画面](assets/ew-v2800h-version-screen.png)

屏幕原文：

```text
*****<< VERSION >>*****
MODEL NO. : L338
FUNC-KEY  : NONE      SND : USE
OS    Ver 01.00  2007/12/19 14:44
APL   Ver 01.00  2007/12/20 21:20
DATA1 Ver 01.00  2007/12/20 21:23
DATA2 Ver --.--  --/--/-- --:--
DATA3 Ver --.--  --/--/-- --:--
```

这说明：

- 用户此前确实进入过诊断/服务界面，不是记错；但这个 `VERSION` 画面不是 `5987` 评论里描述的“Model / BIOS 弹窗”，也没有显示 `BIOS Ver`。
- `L338` 是固件自己报告的内部型号/平台代码，和 `libexword` 的 `gy131,ON,0100` / `gy328` 不是同一套编号。它可能是查找同平台固件、ROM 备份最有用的关键词，但目前没有找到公开的 `L338` 对应表。
- `OS` / `APL` / `DATA1` 的构建时间是 2007-12-19 至 2007-12-20，说明这台机器的固件主体是 2007 年底的早期版本；这不能单独证明它属于 Dataplus 3 还是更早的平台。
- 2026-12-31 用户确认：`Back + Page-up + Power` 只会弹窗、之后 `Right, Right, Enter` 进不去；改用老机型组合 `Left + Back + Delete + Power` 可以进入 TEST MENU（详见 [test-menu.md](test-menu.md)）。已拍到 `MANUAL MENU` 12 项、`USB MENU` 6 项与 `FLASH UTILITIES` 6 项；`SERVICE MENU` 是否要求密码仍待记录，在记录清楚前不要执行任何更新、格式化或恢复操作。

### 三键启动弹窗照片（2026-12-31）

用户拍到三键启动时覆盖在词典目录界面上方的 Model 小窗，归档为 `docs/assets/ew-v2800h-boot-popup.jpg`：

![EW-V2800H 三键启动 Model 弹窗](assets/ew-v2800h-boot-popup.jpg)

屏幕原文：

```text
MODEL : L338
OS  Ver. 01.00
    2007/12/19 14:44
APL Ver. 01.00
    2007/12/20 21:20
```

这张照片确认了两点：

- `5987` 评论所说的启动弹窗在这台机器上确实会出现，显示的型号就是固件内部编号 `L338`，与 `VERSION` 画面一致。
- 弹窗只显示 `MODEL` / `OS Ver.` / `APL Ver.`，**没有单独的 `BIOS Ver` 字段**；`OS` / `APL` 版本和时间与 `VERSION` 画面完全一致。

## 最可能的判断

目前可以写成（2026-12-31 结合 `L3xx` 证据更新）：

> 用户的机器是中国市场 `EW-V2800H（英汉版）`，属于老款 Casio Ex-Word / Dataplus 家族。2026-12-31 实测 USB 为 `CASIO` / `CESG502`（`07cf:6101`），`libexword` 在 `text cn` 模式读到 `gy131,ON,0100` / `gy328` / `SW`，并已成功上传 TXT；用户此前进入的诊断 `VERSION` 画面显示内部 `MODEL NO.: L338`，`OS` 01.00 构建于 2007-12-19、`APL` 01.00 构建于 2007-12-20、`DATA1` 01.00 构建于 2007-12-20。它走的是与社区 Dataplus 工具兼容的 OBEX / TextLoader 路线；`gy328` 不在本地日本/国际型号表中，`L338` 也没有公开对应表。`L338` 落在 DP3 的 `L3xx` 扩展型号区间、`gy328` 紧邻 DP3 子型号，因此**很可能是 DATAPLUS 3 世代、SH3 平台的中国市场变体**；但不能断言它就是某台日本 `XD-SW*` 的同款，也不能使用 XD-SW 的固件。

在拿到本机 BIOS 与可校验 ROM 之前，不应把它称为“日本版 XD-SW4800”，更不应使用 XD 型号的固件。日本市场没有找到公开的 `EW-V2800H` 同款型号表；即使内部平台相同，也不代表固件和词典资源可以互换。
