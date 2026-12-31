# Casio EW-V2800H 调查记录

老款 EX-word 电子词典的 TXT 传输、TEST MENU、SD 卡与自制程序尝试

最后更新：2026-12-31 ｜ 机型：EW-V2800H（L338） ｜ 状态：未刷写、未安装 .d01

网页版：[https://solidzoro.github.io/casio-ex-word-hack/](https://solidzoro.github.io/casio-ex-word-hack/)  
原详细研究索引：[docs/research-index.md](docs/research-index.md)

---

这台机器是 Casio EW-V2800H，中国市场英汉版。机身上写的是 EW-V2800H，之前我写成 EW-2800H。2026-12-31 重新测了一遍：重编 libexword，传了一本 GBK TXT，进了隐藏 TEST MENU，看了 USB 和 SD 卡菜单，试了 library 模式，还离线编译了一个 DP3/SH3 的 .d01 Hello World。

结果：TXT 能传，TEST MENU 能进。library 模式被固件拒绝，.d01 装不上，所以自制程序现在跑不起来。机器没有刷写，也没有格式化。

| 项目 | 结果 |
| --- | --- |
| TXT 传输 | 成功。libexword 的 `connect text cn` 可用，中文 TXT 需要 GBK。 |
| TEST MENU | 可以进入。老机型组合 `Left + Back + Delete + Power` 有效。 |
| USB Speed Test | 不回应 OBEX，不能传文件，也不能安装 .d01。 |
| SD 卡 | 8GB TF 卡（SDHC）不兼容；重分区成 1GB FAT16 后仍然失败。 |
| library 模式 | 被固件拒绝，响应 `0x50`，屏幕提示“该译天下软件不适用本机型”。 |
| hello3.d01 | 已离线编译，660 字节，未安装，也没有实机运行。 |
| 自制 app | 目前不行。缺少可用的安装 / 加载通道。 |

## 目录

- [1. 型号和版本](#1-型号和版本)
- [2. TXT 传输](#2-txt-传输)
- [3. 进入 TEST MENU](#3-进入-test-menu)
- [4. USB Speed Test](#4-usb-speed-test)
- [5. SD 卡和备份路线](#5-sd-卡和备份路线)
- [6. library 模式被固件拒绝](#6-library-模式被固件拒绝)
- [7. 原生 Hello World](#7-原生-hello-world)
- [8. GitHub 项目](#8-github-项目)
- [9. Wi-Fi 机型](#9-wi-fi-机型)
- [10. 结论](#10-结论)
- [11. 资料和链接](#11-资料和链接)

## 1. 型号和版本

网上有人说 EW-V2800H 和日本 XD-SW6400 是同模具同款。查了 PC Watch 2007 年的 XD-SW6400 评测和 ZOL 参数，对不上。两者都是 2007 年 DP3 世代，但内存、尺寸、重量和内部编号不同。

| 项目 | EW-V2800H（本机） | XD-SW6400（日本） |
| --- | --- | --- |
| 内部型号 | `L338` / `gy328` | `L355` / `gy355` |
| 内置内存 | 10 MB | 50 MB |
| 尺寸 | 144.5 × 99 × 14.7 mm | 144.5 × 101.3 × 17.2 mm |
| 重量 | 约 250 g | 约 285 g（含电池） |
| 固件时间 | OS 2007-12-19 / APL 2007-12-20 | 2007 年 1 月上市 |
| 定位 | 中国 · 英汉版 | 日本 · 生活综合 |

本机诊断 VERSION 画面显示 `MODEL NO.: L338`、`FUNC-KEY: NONE`、`SND: USE`、OS 01.00（2007/12/19 14:44）、APL 01.00（2007/12/20 21:20）、DATA1 01.00（2007/12/20 21:23），DATA2 和 DATA3 为空。三键启动弹窗也只显示 MODEL、OS、APL，没有单独的 BIOS Ver 字段。

![EW-V2800H 诊断 VERSION 画面，MODEL NO. L338](docs/assets/ew-v2800h-version-screen.png)

*图 1：诊断 VERSION 画面。MODEL NO. L338，OS / APL / DATA1 均为 01.00，构建时间为 2007 年 12 月。*

libexword 读到 Model `gy131,ON,0100`，Sub `gy328`，Capabilities `SW`。L338 落在 DP3 的 L3xx 区间，gy328 也在 DP3 子型号附近，加上 2007 年 12 月固件和 480×320 屏幕，判断它大概率是 DATAPLUS 3 世代、SH3 平台的中国市场变体。

没有 PVR 和固件镜像，不能确认，也没有找到日本的一对一型号。现在只能说到这个程度：**很可能是 DP3 / SH3，但不是 XD-SW6400 同款，也不能刷 XD-SW 的固件。**

## 2. TXT 传输

原始 libexword 在新 macOS 上编译失败。修改放在 `build/libexword-src`，补丁在 `patches/libexword-modern-macos.patch`，用 `./tools/build-exword.sh` 可以重建 `build/exword`。原始第三方源码没有改动。

```sh
./tools/build-exword.sh
./build/exword
```

词典进入 PC 链接后，在仓库根目录跑通的会话是：

```text
connect text cn
model
capacity
list
send txt/gbk/ubk.txt
list
exit
```

设备返回的型号是 `gy131,ON,0100`，子型号 `gy328`，能力字段 `SW`。容量原始输出是 `Capacity: 10485760 / 10485760`，两个值都是 10 MiB，只作为原始返回值记录。已验证的命令有 `connect text cn`、`model`、`capacity`、`list`、`send`、`delete`；`get` 大文件没有验证，旧实现只按一个 body 处理。

第一次上传的是 `txt/ubk.txt`：UTF-8，355,309 字节，4320 行。设备返回 `uploading...OK, Success`，目录里出现 `*ubk.txt`，但在词典上打开是乱码。TextLoader 按原始字节上传，不会替电脑转码。

先试 GB2312，`iconv` 在第 70 行报 `cannot convert`，说明原文里有 GB2312 之外的字符；改用 GBK 后完整转换成功：

```sh
iconv -f UTF-8 -t GBK txt/ubk.txt > txt/gbk/ubk.txt
```

GBK 版大小为 238,638 字节，4320 行，往返转回 UTF-8 与原文逐字节一致。删除旧文件后重传：

```text
connect text cn
list
delete *ubk.txt
list
send txt/gbk/ubk.txt
list
exit
```

设备返回 `deleting file...OK, Success` 和 `uploading...OK, Success`，目录再次出现 `*ubk.txt`。前面的星号是 libexword 对 Unicode / longname 目录项的标记，不是错误。最后能不能正常显示，还要在词典上重新打开看。可以确定的是，旧 UTF-8 文件已经被 GBK 文件替换。

> **结论：** 主机侧 TXT 传输可用，不需要先进入 TEST MENU。中文 TXT 用 GBK，不要直接传 UTF-8。

## 3. 进入 TEST MENU

一开始按 5987 评论里的 `Back + Page-up + Power`，机器会弹出 Model 窗口，但按 `Right, Right, Enter` 进不去。后来用 `l69d/casio-dataplus-jailbreak` 里记录的老机型组合 `Left + Back + Delete + Power`，可以进入。

```text
1. 完全关机
2. 按住 Left + Back + Delete + Power，约 5 秒
3. 出现弹窗后松开
4. 按 Right 两次，再按 Enter（決定）
```

启动弹窗显示 `MODEL : L338`、`OS Ver. 01.00 2007/12/19 14:44`、`APL Ver. 01.00 2007/12/20 21:20`，没有单独的 BIOS Ver 字段。

![EW-V2800H 三键启动弹窗，显示 MODEL L338](docs/assets/ew-v2800h-boot-popup.jpg)

*图 2：三键启动弹窗。MODEL L338，OS 01.00，APL 01.00。*

![EW-V2800H MANUAL MENU 12 项英文菜单](docs/assets/ew-v2800h-manual-menu.jpg)

*图 3：MANUAL MENU 首页，英文菜单共 12 项。*

进入后看到的 `MANUAL MENU` 共 12 项：

1. DISPLAY CHECK
2. MEMORY CHECK
3. FLASH CHECK
4. INPUT CHECK
5. SD-Card CHECK
6. AUDIO CHECK
7. USB CHECK
8. OTHERS CHECK
9. BACK LIGHT CHECK
10. FLASH UTILITIES
11. SERVICE MENU
12. FULL RESET (CONFIG & DICS)

拍到的子菜单：`DISPLAY CHECK` → `SUB DISPLAY MENU`，有 MENU-1 到 MENU-5，MENU-5 副屏显示日文 `手書きパネル コントラスト設定`；`USB CHECK` → `USB MENU` 6 项；`FLASH UTILITIES` 6 项。

![EW-V2800H SUB DISPLAY MENU](docs/assets/ew-v2800h-sub-display-menu.jpg)

*图 4：SUB DISPLAY MENU，MENU-1 到 MENU-5。*

![EW-V2800H USB MENU 6 项](docs/assets/ew-v2800h-usb-menu.jpg)

*图 5：USB MENU，6 项 USB 测试。*

![EW-V2800H FLASH UTILITIES 菜单](docs/assets/ew-v2800h-flash-utilities.jpg)

*图 6：FLASH UTILITIES，包含 DATA OUT / DATA IN / USERAREA COPY / 格式化。*

下面的作用说明参考了同代 XD-SW6400 的社区记录，本机没有逐项执行：

| 项目 | 作用 | 说明 |
| --- | --- | --- |
| `DATA OUT` | Flash → SD，只读设备，写 SD | 固件 dump 路线，需要可用 SD 卡。本次未执行。 |
| `DATA IN` | 把数据写回 Flash | 没有校验过的镜像不要选。 |
| `USERAREA COPY(DRV0 → SD)` | 用户区复制到 SD，只读设备 | 可先验证 SD 链路。本次未执行。 |
| `USERAREA COPY(SD → DRV0)` | 用 SD 覆盖用户区 | 会覆盖用户区，没备份不要选。 |
| `TJFS PHYSICAL FORMAT` | 物理格式化内部 TJFS 文件系统 | 会破坏内部数据。不是格式化 SD 卡。 |
| `FORCE STRONG FORMAT` | 强制格式化 | 会破坏内部数据。 |

`SERVICE MENU` 没有进入，不知道是否要求密码；`FULL RESET (CONFIG & DICS)` 会清配置和词典数据，不要选。TEST MENU 是维修检查菜单，不是安装自制程序的入口。

> **注意：** 这次只做了只读观察，没有执行 DATA OUT、USERAREA COPY、DATA IN、格式化、SERVICE MENU 或 FULL RESET。如果只是传 TXT，不需要进入 TEST MENU。

## 4. USB Speed Test

路径是 `MANUAL MENU → 7. USB CHECK → 3. Speed Test`。进入后设备重新枚举，USB 身份还是 `CASIO CESG502`（`07cf:6101`），Full Speed 12 Mb/s，一个 vendor-specific 接口，三端点布局和普通 PC 链接一样。

| 端点 | 地址 | 类型 / 最大包 |
| --- | --- | --- |
| Bulk OUT | `0x01` | Bulk，64 字节 |
| Bulk IN | `0x82` | Bulk，64 字节 |
| Interrupt IN | `0x83` | Interrupt，8 字节，interval 2 |

用 `build/exword` 向 Bulk OUT 发送 11 字节的 OBEX `connect text cn`：写入成功，但等 6 秒和 20 秒都没有响应。直接读 Bulk IN，没有有效数据，只有约每 500 ms 一次的 0 字节完成或超时；Interrupt IN 也没有有效负载。再写入 64 字节递增图案 `0x40..0x7f`，设备接收了，但没有回显。

探测时设备从 macOS 的 USB 设备列表里消失过一次，重新进模式后恢复，没有变砖。结论：`USB SPEED TEST` 是工厂 / 维修用的 USB 测试模式，不是 PC 链接、TextLoader 或 Library，不回应 OBEX，不能传 TXT，也不能安装 .d01。其他 USB 菜单项协议未知，没有继续灌数据。

## 5. SD 卡和备份路线

我拿了一张 8GB TF 卡加 SD 卡套插入，机器提示需要格式化，但试了几次都失败。插到 Mac 上看是正常的：卷名 `8GV1`，8.0 GB，MBR，FAT32，可读写。

后来在 Mac 上重新分区成 MBR / `DOS_FAT_16` / `CASIO1G`，只留 1.0 GB 分区和约 7.0 GB 未分配空间，安全弹出后再插回词典。设备仍然提示“格式化不正确”。

8GB 卡按规范属于 SDHC（SD 2.0）。2007 年的 DP3 机器使用标准 SD（SD 1.x，≤2GB，同代 XD-SW6400 的上限约 1GB），不支持 SDHC。分区缩小不会改变卡的 SDHC 协议，TF 卡套也可能增加兼容问题。

> 以后如果要试备份，需要一张全尺寸标准 SD 卡，非 SDHC / SDXC，512MB、1GB 或 2GB，最好 1GB FAT16。插入后先走 `MANUAL MENU → 5. SD-Card CHECK`，确认能识别，再考虑 `USERAREA COPY(DRV0 → SD)` 和 `DATA OUT`。

`FLASH UTILITIES` 里的 `TJFS PHYSICAL FORMAT` / `FORCE STRONG FORMAT` 格式化的是词典内部文件系统，不是 SD 卡，不能用来修卡。因为没有可用 SD 卡，USERAREA COPY 和 DATA OUT 都没有执行，也没有固件备份。

## 6. library 模式被固件拒绝

libexword 的 `dict install` 要求先进入 library 模式。本机实测：

| 连接命令 | 响应 | 结果 |
| --- | --- | --- |
| `connect text cn` | `0x20` | 成功，可 list / send / delete TXT |
| `connect library cn` | `0x50` | 失败，屏幕提示“该译天下软件不适用本机型” |
| `connect library ja` | `0x50` | 失败，随后设备从 USB 消失 |

![EW-V2800H 屏幕提示该译天下软件不适用本机型](docs/assets/ew-v2800h-pc-link-rejected.jpg)

*图 7：library 连接被拒时的屏幕提示：“该译天下软件不适用本机型 / 按[输入]键，关闭该窗口”。*

`0x50` 在 OBEX 错误码里对应 Internal Server Error；libexword 只把 `0x20` 当成功。两种 library 连接的 version / locale 字节都符合 `protocol.txt`，不是参数写错。失败一次后设备会重新枚举 USB，再失败会离开 USB；按退出回到词典界面，再重新进入 PC 链接即可。

在 text 模式下执行 `dict list`，工具只返回 `Only available in library mode.`。因此不能通过 `dict install` 安装 .d01。这次没有执行 dict install、dict reset、dict auth、format、OS UPDATE 或任何固件写入。

日本 XD-SW6400（DP3）可以连 `library ja`，中国 EV-SP2900（DP4）也可以连 `library cn`。EW-V2800H 的 0x50 是这台固件自己的限制，可能只带 TextLoader，不带 Library / 附加词典功能。

## 7. 原生 Hello World

离线编译了一个 DP3/SH3 的 .d01，不是 TXT，也不是 DP5/6/7 的 HELLO：

```text
apps/hello-dp3/build/cn/HDPL3/hello3.d01
```

文件大小 660 字节，头是 `CASIODICPLUGIN10`，模块名 `hello3`，APPID `HDPL3`。参考 `dictscript` 的 `copy_nand`，使用 DP3 的文本 syscall：`sys_0x07()` 准备 / 清空文本显示，`sys_printxy`（syscall 0x1b）写文本，`sys_0x01` 刷新区域。

工具链使用旧版 devkitPro 的 SH3 工具，参数为 `-mb -m3 -mexword -mrenesas`、`-nostdlib`。目标是 SH3 大端，入口 `0x70000080`，RAM 起点 `0x7400004c`，系统入口指针位于 `0x74000000`。

```c
origin = has_casiodics_header() ? 0 : -48;

title_font.w1 = 0;
title_font.idx = 1;
title_font.size = 0x10;
title_font.style = 0x01;

sys_0x07();
sys_printxy(24 + origin, 24, "Hello, world!", &title_font);
sys_printxy(24 + origin, 56, "Native DP3 / SH3 add-on", &body_font);
sys_printxy(24 + origin, 80, "Returning to menu...", &body_font);
sys_0x01(origin, 0, SCREEN_WIDTH, SCREEN_HEIGHT);

wait_briefly();
return -2;
```

程序会显示三行：`Hello, world!`、`Native DP3 / SH3 add-on`、`Returning to menu...`，忙等约几秒后 `return -2` 返回菜单。它检查 `0x8000ff80` 处是否有 `CASIODICS` 头来决定横向偏移：有头为 0，无头为 -48，对应 480 宽屏。

静态检查通过：ELF32、大端、Renesas SH、`sh3` 标记；入口 0x70000080；反汇编里能看到 syscall 号 7、1、0x1b；字符串和 `infdpcn1` 元数据都在。

> **没有安装：** 这个 hello3.d01 从未在实机上安装或运行。library 模式被拒，目前没有安装通道。以后即使找到通道，还要先修 libexword 的 dict.c 里 64 位 long 导致的 _crypt() 越界问题，并准备可恢复备份。

现在的情况：**程序能写、能编译，源码和产物都在；但按这台机器现在的固件，不能安装，也不能运行。**

## 8. GitHub 项目

看过的项目按平台分开记。DP3 资料和 DP5/6/7 的 SH4A 项目不能混用。

| 项目 | 目标平台 | 内容 | 对本机 |
| --- | --- | --- | --- |
| `l69d/casio-dataplus-jailbreak` | DP3 · XD-SW6400 | 测试菜单、Flash 工具、SD 限制、USB 探测 | 同代参考，不是本机，也不是公开安装器 |
| `brain-hackers/exword-template` | DP5/6/7 · SH4A | add-on 骨架和 Hello World，dict install HELLO | 架构不同，不能用于 DP3 / SH3 |
| `brijohn/gnuboy-ex`<br>`brijohn/libdataplus` | DP5+ · SH4A | Game Boy Color 模拟器、设备侧图形库 | SH4A，framebuffer 0xAC200000，不可安装 |
| `ToTo-40417/exword-hardware-dump` | DP5/6/7 · SH4A | 硬件诊断 add-on，写 HWINFO.TXT | 不是固件 / RAM dumper，也不适用于 DP3 |
| `TheRainbowPhoenix/RRDMP` | DP5+ · SH4A | 实验性 ROM32 / RAM16 → SD dumper | 硬编码 SH4A 地址，不要装到本机 |
| `dictscript/dictscript` | DP3 与 DP5/6 | 有 DP3 = SH3 地址分支、NOR dump 和 infodp3 元数据 | 最相关的 DP3 线索，但 EW-V2800H 未验证 |
| `kuroma6666/exword-dataplux` | DP10 / DP5 原型 | 把 Linux 6.18.65 移植到 EX-word，通过 .d01 启动 | DP1–4 不支持，没有 DP3 方案 |

### exword-hardware-dump

这是硬件诊断 add-on，不是固件 / RAM dump 工具。它读取 PVR、PRR、FRQCR、ROM header，测时钟和内存，结果写到内部存储 `HWDMP/_USER/HWINFO.TXT`。README 写明理论目标是 DP5/6/7，完整实机验证只有 XD-B4800（DP6）与 XD-N6500（DP7），而且明确不 dump firmware / RAM。对 EW-V2800H 不适用。

### RRDMP

这是 2026 年 10 月的实验性 ROM32 / RAM16 → SD dumper，硬编码 `0x80000000` 的 32 MiB ROM 窗口和 `0x8C000000` 的 16 MiB RAM 窗口，不检查 CASIODICS header。README 自己注明 CI 能编译不等于硬件验证过，高地址读取可能 fault 或有 MMIO 副作用。DP3 的 MEM_dumper 用的是 `0x88000000`，所以不要安装到本机。

### dictscript

这几个项目里，只有 dictscript 明确区分了 DP3 = SH3 和 DP5/6 = SH4A。`MEM_dumper` 对 DP3 使用 RAM `0x88000000` / 片上 `0xA5600000`；`NOR_dumper` 在 `0x8000FF80` / `0x8001FF80` 找 CASIODICS header，并按 header 里的 `nor_size` 导出；元数据有日文 `infodp3` 和中文 `infdpcn1`。但型号表里 EW-V2800H 一行全是空的，也没有在 gy328 / L338 上验证过。可以继续离线看源码，但不要把 mdump.d01 / ndump.d01 直接装进这台机器。

### exword-dataplux

Dataplux 的目标是把 Linux 6.18.65 移植到 EX-word，通过 .d01 add-in 加载器启动。公开成果只有 DP10 的 XD-Y6500 / XD-JTY6030 进入 BusyBox shell，以及 DP5 原型 XD-A4850 跑起基本命令；README 明确列出 DP1–4 和 DP6–9 不支持，也不提供固件、dump、字体、内核二进制或安装步骤。它会覆盖 OS 区域且无法返回原系统。对 DP3 的 EW-V2800H 没有直接帮助。

### l69d/casio-dataplus-jailbreak

对理解 DP3 很有用，但它研究的是 XD-SW6400（L355 / gy355），不是 EW-V2800H。它确认同代 XD-SW6400 的 `library ja` 可连、测试菜单和 Flash 工具结构、SD 约 1GB 上限且不支持 SDHC；还记录了 USB OS update 不是 OBEX，写入 33 字节非固件数据会让别人那台机器显示 ERROR 掉线后重启。那是别人的机器，本机没有做。它不提供公开的 DP3 add-on 安装器。

## 9. Wi-Fi 机型

卡西欧有 Wi-Fi 机型，但比这台晚很多。2020 年的 XD-SX 系列 13 款机型，包括 XD-SX3800、XD-SX4200、XD-SX4800、XD-SX4900、XD-SX6500、XD-SX8500、XD-SX20000 等，支持 IEEE 802.11 b/g/n、2.4GHz；后来的 XD-SX2000（2022）、XD-SX4820 等也有 Wi-Fi。

Wi-Fi 只用于连接卡西欧自己的追加内容下载页面，不是开放互联网、浏览器或第三方 app 平台。中国市场的 E-W / E-XA 产品页也把无线通信功能写成“用于拓展学习资源下载”。EW-V2800H 没有 Wi-Fi 硬件，也早于这个时代。

## 10. 结论

分三件事看：

- 当电子词典、读 TXT：可以用。GBK 文本传输路径已经跑通。
- 保存老硬件资料：有价值。照片、型号、协议、补丁和编译产物都在仓库里。
- 运行自制 app：目前不行。需要同时解决可恢复备份、安装 / 加载通道、匹配的运行环境三件事。

备份目前被 SD 卡挡住：没有可用 SD 卡，USERAREA COPY 和 DATA OUT 都没法执行。安装通道被固件挡住：library 模式返回 0x50，没有公开绕过方法。运行环境也没有确认：PVR、内存映射和 DP3 add-in 加载路径都没有在本机验证。公开 homebrew 都是 DP5/6/7 的 SH4A 项目，DP3 本身没有成熟通用加载器，这台中国变体也没有项目实机验证。

如果以后还要试，我会按这个顺序：

1. 继续用 `build/exword` 的 `connect text cn` 管理 GBK TXT。
2. 买一张标准 SD 卡，先做 `SD-Card CHECK`，再考虑 `USERAREA COPY(DRV0 → SD)` 和 `DATA OUT`；拿到 dump 后只在电脑上离线分析。
3. 只读记录 `SERVICE MENU` 是否要求密码、能看到哪些条目，不猜密码，不改设置。
4. 离线读 dictscript 的 DP3 分支和 infodp3 / infdpcn1 元数据；有备份和恢复验证后，才谈安装 hello3.d01。

> **不要做：**
>
> - 不要选 `FULL RESET (CONFIG & DICS)`、`DATA IN`、`USERAREA COPY(SD → DRV0)`、`TJFS PHYSICAL FORMAT`、`FORCE STRONG FORMAT`。
> - 不要在没备份、没镜像、没恢复方案时选择 OS UPDATE，也不要刷入 XD-SW 系列固件。
> - 不要把 DP5/6/7 的 SH4A .d01（HELLO、GNUBY、HWDMP、RRDMP 等）装到这台很可能是 DP3 / SH3 的机器上。
> - 不要运行 `dict reset`、`format`、未知的 `delete`，也不要在 SERVICE MENU 猜密码。
> - 备份可能包含用户资料和词典版权内容，不要原样公开上传。

## 11. 资料和链接

仓库里的详细记录：

- [docs/research-index.md](docs/research-index.md)：原详细研究索引
- [docs/final-summary-2026-12-31.md](docs/final-summary-2026-12-31.md)：全部调查的总档案
- [docs/device-identity.md](docs/device-identity.md)：型号、VERSION、启动弹窗和规格对照
- [docs/test-menu.md](docs/test-menu.md)：TEST MENU 组合键、菜单和风险
- [docs/transfer-2026-12-31.md](docs/transfer-2026-12-31.md)：libexword 构建和 GBK TXT 重传
- [docs/library-mode-rejected-2026-12-31.md](docs/library-mode-rejected-2026-12-31.md)：library 模式 0x50 被拒
- [docs/native-hello-dp3.md](docs/native-hello-dp3.md)：DP3 / SH3 hello3.d01 的实现
- [docs/source-github-homebrew.md](docs/source-github-homebrew.md)：GitHub 项目逐项评估
- [docs/usb-check-speed-test-2026-12-31.md](docs/usb-check-speed-test-2026-12-31.md)：USB 菜单、Speed Test 和 SDHC 实验

外部来源：

- [Wiesmann 5987：It's OBEX](https://wiesmann.codiferes.net/wordpress/archives/5987)
- [Wiesmann 5877：Hacking the Ex-Word Dataplus 2](https://wiesmann.codiferes.net/wordpress/archives/5877?lang=en)
- [Wiesmann 27714：Compiling LibExWord on Mac OS X](https://wiesmann.codiferes.net/wordpress/archives/27714?lang=en)
- [PC Watch 2007-02-05：XD-SW6400 评测](https://pc.watch.impress.co.jp/docs/2007/0205/jisho011.htm)
- [PC Watch 2007-01-22：13 款新机发布稿](https://pc.watch.impress.co.jp/docs/2007/0122/casio.htm)
- [ZOL：EW-V2800H（英汉版）参数页](https://wap.zol.com.cn/138/137958/param.html)
- [GitHub：l69d/casio-dataplus-jailbreak](https://github.com/l69d/casio-dataplus-jailbreak)
- [GitHub：dictscript/dictscript](https://github.com/dictscript/dictscript)
- [GitHub：ToTo-40417/exword-hardware-dump](https://github.com/ToTo-40417/exword-hardware-dump)
- [GitHub：TheRainbowPhoenix/RRDMP](https://github.com/TheRainbowPhoenix/RRDMP)
- [GitHub：kuroma6666/exword-dataplux](https://github.com/kuroma6666/exword-dataplux)

---

Casio EW-V2800H 调查记录 ｜ 2026-12-31

设备状态：未刷写、未格式化、未安装任何 .d01。TXT 传输可用，GBK 版本已上传。
