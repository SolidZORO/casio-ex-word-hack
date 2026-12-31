# GitHub 上的 EX-word homebrew 与 dump 工具

整理时间：2026-12-31。对应本地克隆目录：`_GIT_IGNORE__/3rd_repo/`。

## 先说结论

1. EX-word 上**确实存在公开的 add-on homebrew 路线**：把 C 程序编译成 `.d01`，通过 `libexword` 的 `dict install` 当作“附加内容”安装，词典的 add-in 启动器会运行它。`exword-template` 的 `Hello, world!`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP` 都是这条路线。
2. 但这条路线按硬件代际分叉。公开的 `exword-template` / `libdataplus` / `gnuboy-ex` / `exword-hardware-dump` / `RRDMP` 都面向 **DATAPLUS 5/6/7 的 SH4A**；而 `dictscript` 的资料把 **DATAPLUS 3 标为 SH3**，并给出了另一套内存地址。
3. 用户的 `EW-V2800H`（`gy131,ON,0100` / `gy328` / `L338` / 480×320 / 2007-12 固件）有很强的证据属于 **DATAPLUS 3 世代、SH3 平台**，但**没有**被任何公开工具在实机验证过，也不在 `libexword 2.0-dev` 的型号表里。
4. 因此：`RRDMP`、`exword-hardware-dump`、`exword-template` 的 Hello World 都**不要直接装到这台机器上**。`RRDMP` 连 RAM 基址都写的是 SH4A 的 `0x8C000000`；DP3 的 `MEM_dumper` 分支用的是 `0x88000000`。
5. 目前与 DP3 最相关的是 `dictscript` 的 `NOR_dumper` / `MEM_dumper` / `copy_nand`：它们用原厂设备侧 `libexword`，元数据里有 `infodp3.htm`，`MEM_dumper` 源码里明确有非 `0x10300B00` 的 DP3 地址分支。但这些工具也没有在 `EW-V2800H` 上确认过，运行前必须先有备份和恢复手段。

## 本机为什么判断是 DATAPLUS 3 / SH3

### 支持“DP3 世代”的证据

| 证据 | 内容 |
| --- | --- |
| `libexword 2.0-dev` 型号表 | DP2 的扩展型号是 `L271`；DP3 是 `L350` / `L351` / `L352` / `L355` / `L392`；DP4 从 `L808` 开始。本机诊断 `VERSION` 画面是 `L338`，正落在 `L3xx` 区间。 |
| 子型号区间 | DP2 子型号 `gy271`–`gy282`；DP3 子型号 `gy331`（EW-H6000）/ `gy350`（XD-SW4800）/ `gy352`（XD-SW9400）/ `gy355`（XD-SW6400）/ `gy392`（XD-GW9600）。本机 `gy328` 紧邻 DP3 起点。 |
| 固件时间 | 本机 `OS 01.00 2007/12/19`、`APL 01.00 2007/12/20`；DP3 / XD-SW 正是 2007 年那一代。 |
| 屏幕规格 | 本机第三方参数页为 5 英寸 480×320；DP5+ 的 `libdataplus` 则硬编码 528×320 RGB565。 |
| 2007 年 PC Watch 规格 | 日本 `XD-SW` 世代（含 `XD-SW6400`）为 5 型单色 480×320、2×7 号电池、SD/USB、带手写面板；与 `EW-V2800H` 的技术代际一致。但 `XD-SW6400` 是 50MB / 144.5×101.3×17.2mm / 约 285g，`EW-V2800H` 是 10MB / 144.5×99×14.7mm / 250g，并非同模具同款。详见 [source-pcwatch-2007.md](source-pcwatch-2007.md)。 |
| 协议型号前缀 | 本机 `gy131,ON,0100` 与所有 DP2–DP7 型号同属 `gy131` 前缀，说明 `gy131` 本身不能区分代际，必须看子型号和扩展型号。 |

### 不能写成“和 XD-SW 完全同款”的原因

- `libexword 2.0-dev` 的 `models.txt` 里没有 `EW-V2800H`、`gy328`、`L338`。
- `dictscript` 的用户贡献型号表里虽然有 `EW-V2800H` 这一行，但 Generation / Model / Sub-model / Extended-model / USB ID / Product ID 全是空的；它只证明社区知道这个型号存在，不证明支持。
- 本机型号串是 `gy131,ON,0100`，而 `XD-SW4800` / `XD-SW6400` / `XD-SW9400` 都是 `gy131,ON,0101`；本机子型号是 `gy328`，不是 `gy350` / `gy355` / `gy352`。
- 外壳模具、屏幕尺寸、键盘布局相同，不等于固件、键盘矩阵、寄存器、词典数据和区域设置可以互换。

所以准确说法是：**`EW-V2800H` 很可能是 DATAPLUS 3 世代的中国市场变体，平台应为 SH3；它不是已确认的 XD-SW 同款，也不能使用 XD-SW 的固件。**

## 两套硬件平台的关键差异

以下来自 `dictscript/docs/interrupts.md` 与 `dictscript/softwares/run-on-dictionary/MEM_dumper/src/mem_dumper.c`：

| 项目 | DATAPLUS 3（SH3） | DATAPLUS 5/6/7（SH4A） |
| --- | --- | --- |
| CPU | SH3 | SH4A |
| PVR 判据 | 非 `0x10300B00`（`MEM_dumper` 的 else 分支） | `0x10300B00` |
| 主 RAM 基址（`MEM_dumper`） | `0x88000000` | `0x8C000000` |
| 片上内存基址（`MEM_dumper`） | `0xA5600000` | `0xFD800000` |
| 显示 | 本机规格为 480×320 | `libdataplus`：528×320 RGB565 |
| framebuffer | `libdataplus` 未覆盖 | `0xAC200000`（`libdataplus/src/graphics/lcdc.c`） |
| 工具链 / 库 | `dictscript` 用原厂设备侧 `libexword`（`-lexword`） | `devkitSH4` + `libdataplus`（`-ldataplus -lgraphics -lsh4a`） |
| add-on 元数据示例 | `infodp3.htm` / `infogt3.htm`；中国版 `infdpcn1.htm` / `infgtcn1.htm` | `infodp5.htm` / `infogt5.htm`；中国版 `infdpcn3.htm` / `infgtcn3.htm` |

结论：**SH4A 的 `.d01` 不能因为“都是 EX-word add-on”就认为能在 SH3 机器上运行。** 错误架构的 add-on 可能根本不启动、启动后崩溃重启；`gnuboy-ex` 的 issue 和 `dictscript` 的刷机说明都警告不兼容设备有变砖风险。

## 各仓库是什么

### `brain-hackers/exword-template`

- 本地：`_GIT_IGNORE__/3rd_repo/exword-template`
- HEAD：`ade4d5771e576cb660b962b9f14e04158d59fcb0`（2026-11-23）
- 定位：DATAPLUS 5/6/7 的 add-on 骨架，README 标题即 `CASIO EX-word DATAPLUS 5/6/7 Project Skeleton`。
- `src/main.c` 就是真正的程序版 Hello World：黑底白字显示 `Hello, world!`，按 POWER 或 BACK 退出。
- 依赖 `devkitSH4` 与 `brijohn/libdataplus`；`Makefile` 链接 `-ldataplus -lgraphics -lsh4a`。
- 生成 `build/ja/HELLO` 与 `build/cn/HELLO`，用 `dict install HELLO` 安装。
- README 自己注明：部分 DATAPLUS 7 机型 reportedly 也跑不了。

### `brijohn/gnuboy-ex`

- 本地：`_GIT_IGNORE__/3rd_repo/gnuboy-ex`
- HEAD：`ba5a5d2ba371b8022d60fee1c02495545fec7877`（2018-11-13）
- 定位：Game Boy Color 模拟器移植到 EX-word，是这条 homebrew 路线最早的公开证明之一。
- 同样面向 DP5/6/7 的 SH4A 平台。
- 社区 issue 里已有多个“能安装、列表能看到，但选择后回到菜单/崩溃”的案例（DataPlus 6、`E-Z200` 等），说明即使同一代也可能因固件或机型差异启动失败；不兼容设备有变砖警告。

### `brijohn/libdataplus`

- 本地：`_GIT_IGNORE__/3rd_repo/libdataplus`
- HEAD：`fd4681fe0873700acfcb7128af18622d4f5e70a5`（2018-10-19）
- 定位：在 EX-word 上写程序用的底层库，包含 graphics、syscalls、`sh4a` 输入等。
- 硬编码 `vram = 0xac200000`；目录里是 `include/sh4a/`，没有 SH3 目标。

### `ToTo-40417/exword-hardware-dump`

- 本地：`_GIT_IGNORE__/3rd_repo/exword-hardware-dump`
- HEAD：`1ca200d2b061b6f59cb8defe6dac45f8bea78fef`（2026-09-28）
- 定位：homebrew **硬件诊断**，不是 PC 工具，也不是固件/RAM dump 工具。
- README 写理论目标 DATAPLUS 5/6/7；实机完整验证仅 `XD-B4800`（DP6）与 `XD-N6500`（DP7）；DP5 及其他代际未确认。
- 读取 PVR、PRR、FRQCR、ROM header；用 RTC + TMU2 测时钟并恢复 TMU2；做 256 KiB 分块分配/写端点/释放测试；结果写到内部存储 `HWDMP/_USER/HWINFO.TXT`。
- 明确不做未知地址扫描，也不 dump firmware/RAM。
- `docs/TESTED_HARDWARE.md` 的两台实测机器 PVR 都是 `0x10300b00`，framebuffer 528×320 RGB565，NOR header size 33,554,432 字节。
- 对 `EW-V2800H`：不在支持范围，且 SH4A 代码无法当作 DP3/SH3 诊断工具使用。

### `TheRainbowPhoenix/RRDMP`

- 本地：`_GIT_IGNORE__/3rd_repo/RRDMP`
- HEAD：`3afc80daff034cd2031afb7b0273c38804a7159f`（2026-10-14）
- 定位：**ROM32 / RAM16 dumper add-on**，把选定的地址窗口原样写到 SD 卡。
- 来源：基于 `TheRainbowPhoenix/exword-xd-a8500-TEST`（XD-A8500 是 DATAPLUS 5）和 `dictscript` 的 NOR dump syscall 流程改写。
- 构建：原版 `devkitSH4` + 原版预编译 `libdataplus`，链接 `-ldataplus -lgraphics -lsh4a`。
- 输出：

| 选择 | 区域 | 起止地址 | 大小 | SD 文件 |
| --- | --- | --- | --- | --- |
| Enter | ROM32 | `0x80000000`–`0x81FFFFFF` | 32 MiB | `\\crd0\ROM32A.BIN` / `ROM32B.BIN` |
| Page Down | RAM16 | `0x8C000000`–`0x8CFFFFFF` | 16 MiB | `\\crd0\RAM16A.BIN` / `RAM16B.BIN` |
| T | SD 探针 | 无 | 16 字节 | `\\crd0\SDTSTA.TXT` / `SDTSTB.TXT` |

- 操作：先选类型，**松开按键再按一次 Enter 确认**；BACK/POWER 退出。已有 A/B 文件时不覆盖、不删除。
- 代码硬编码 `NOR_BASE 0x80000000`、`RAM_BASE 0x8C000000`、`SIZE_16 0x01000000`、`SIZE_32 0x02000000`；不检查 `CASIODICS` header，源码注释理由是“target's first known header did not match”。
- README 明确：只是读地址并写普通文件，不主动写 firmware/RAM；但地址范围可能含未映射地址，读取可能导致重启；实时 RAM 会变化且可能含隐私数据；**CI 能编译不代表实机验证过**。
- GitHub 元数据：0 star、0 fork、5 次提交（均 2026-10-14），open issue #1 还在提议增加 add-in `0x74000000–0x74FFFFFF`、RS `0xFD800000–0xFD80FFFF` 等窗口，并自己注明高地址读取可能 fault 或有 MMIO 副作用、CI 不证明硬件可读。
- 对 `EW-V2800H`：**不能直接用**。它是 SH4A 构建；即使能启动，RAM16 的 `0x8C000000` 也是 DP5+ 地址，DP3 的 `MEM_dumper` 用的是 `0x88000000`；ROM32 的 32 MiB 硬编码、无 header 校验也不适合未知的老机器。不要安装。

### `dictscript/dictscript`

- 本地：`_GIT_IGNORE__/3rd_repo/dictscript`
- HEAD：`3583e9d8210054e32d173ff3f2e175d084e9d388`（2025-10-16）
- 定位：处理 2010 年代 Casio EX-word 固件（NOR/NAND）的工具集，含 PC 端 `nor_parse.py` / `nor_build.py` / `nand_build.py`，以及词典端 add-on：`copy_nand`、`MEM_dumper`、`NOR_dumper`。
- 文档 `docs/interrupts.md` 明确分节：`SH4A (DP5, DP6)` 与 `SH3 (DP3)`；DP5+ LCD 是 528×320 RGB565，framebuffer `0xAC200000`。
- `MEM_dumper/src/mem_dumper.c`：
  - 读 PVR（`0xff000030`）；
  - `pvr == 0x10300B00` → 外部内存 `0x8C000000`，片上 `0xFD800000`（SH4A / DP5+）；
  - 否则 → 外部内存 `0x88000000`，片上 `0xA5600000`（SH3 / DP3）；
  - 通过 `CASIODICS` header（`0x8000FF80` 或 `0x8001FF80`）和 header 中的型号估算内存大小。
- `NOR_dumper/src/nor_dumper.c`：
  - 同样在 `0x8000FF80` / `0x8001FF80` 找 `CASIODICS` header；
  - 用 header 里的 `nor_size`（不是写死 32 MiB）把 `0x80000000` 起的 NOR 写到 `\\crd0\` 或 `\\drv0\` 的 `<model>_NOR.BIN`。
- 元数据：日文构建用 `infodp3.htm` / `infogt3.htm`，中文构建用 `infdpcn1.htm` / `infgtcn1.htm`；这与 DP5/6/7 模板的 `infodp5` / `infdpcn3` 不同。
- `docs/model-and-addon-list.md` 有 `EW-V2800H` 行但字段为空；项目 README 自称面向 2010 年代机型，`nand_build` 只定义了 DP4/5/6 布局，DP3 只在中断文档和 `MEM_dumper` 分支中出现。
- 对 `EW-V2800H`：**这是目前最值得继续研究的仓库**，因为它是这批资料里唯一明确写出 DP3 / SH3 地址分支并带 `infodp3` 元数据的。但仍没有任何证据表明 `EW-V2800H` / `gy328` / `L338` 实机装过并跑通这些 add-on；安装本身也有风险。

### 相关的 ToTo-40417 项目（本轮未克隆）

`exllm`、`exllm-exword`、`exllm-model-check`、`exword-ram-scanner`、`exword-gnuboy-save-importer`。它们与 `exword-hardware-dump` 同属较新的 SH4A / DP5+ 生态，不能直接外推到 DP3。

## `dict install` 的真实含义

`libexword` 的 `dict install <APPID>` 最初用于安装官方附加词典，但也被 homebrew 用来安装 `.d01` add-on：

```text
connect library cn   # 或对应区域
dict auth <user>
dict install HELLO
```

安装成功后，add-on 会出现在词典的附加内容列表里；选择后由词典系统加载并执行 `.d01`。所以“能 `dict install`”不等于“这台机器的 CPU/固件能运行它”。安装前至少需要确认：

1. 目标机器与 add-on 的 CPU 代际、区域元数据匹配；
2. 有办法恢复（备份、测试菜单或可重刷介质）；
3. 该 add-on 已在同代机型上验证过，或至少有清晰的失败回退方案。

不要对 `EW-V2800H` 运行 `dict reset`、格式化或任何会清除现有附加内容的命令；本次没有在本机安装任何 `.d01`。

## 对本机下一步的建议

1. **不要安装** `RRDMP`、`exword-hardware-dump`、`exword-template` 的 `HELLO` 或 `gnuboy-ex` 到 `EW-V2800H`。它们都是 SH4A / DP5+ 产物。
2. 先恢复对测试菜单的访问（`5987` 评论的三键组合，`dictscript` 文档也给出同一组合：Exit + Page Up + Power 约 5 秒，松开后右键两次 + Enter），只读记录 `Model` / `BIOS Ver`；如果能进 `SERVICE MENU`，先确认 SD 卡和备份功能，不碰 `OS UPDATE`、格式化、`DATA IN`。
3. 把 `dictscript` 当作 DP3 方向的主要 upstream：先离线阅读 `MEM_dumper` / `NOR_dumper` 源码和 `infodp3` / `infdpcn1` 元数据，确认能否用原厂设备侧 `libexword` 重建；不要在唯一一台实物上直接安装未经确认的 `mdump.d01` / `ndump.d01`。
4. 如果目标是真正的 Hello World：需要先拿到本机 NOR/NAND 备份并确认平台（PVR、内存布局、add-in 加载路径），再基于 DP3 兼容的 `libexword` 写最小 add-on。公开的 `exword-template` 只能作为 DP5+ 参考，不能直接编译给这台机器用。

## 相关文档

- [device-identity.md](device-identity.md)：本机型号、版本画面与代际判断
- [test-menu.md](test-menu.md)：测试菜单按键与安全边界
- [protocol-and-tools.md](protocol-and-tools.md)：OBEX 协议与 `libexword`
- [research-roadmap.md](research-roadmap.md)：阶段 4 的自制程序路线
- [../sources/README.md](../sources/README.md)：本地克隆与快照清单
