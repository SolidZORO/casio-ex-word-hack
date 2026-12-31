# Casio EW-V2800H 研究档案

> 这是仓库最初的详细研究索引。长文版见根目录 [README.md](../README.md)，网页版见 [GitHub Pages](https://solidzoro.github.io/casio-ex-word-hack/)。

这是一个围绕用户这台 Casio 老款电子词典的资料库。当前设备信息：

- **长文版总览（GitHub Pages）**：[https://solidzoro.github.io/casio-ex-word-hack/](https://solidzoro.github.io/casio-ex-word-hack/)（源码：[../index.html](../index.html)）。从设备身份、TXT 传输、隐藏 TEST MENU、USB / SD 实验，到原生 DP3/SH3 Hello World 与安装通道被拒的完整叙述。
- 本机型号已由用户确认是 `EW-V2800H`；早先写作 `EW-2800H`。公开资料对应中国市场 `EW-V2800H（英汉版）`。
- 它不是常见的日本国内 `XD-*` 销售型号；目前没有找到日本国内一一对应型号。2026-12-31 实测 USB 为 `CASIO / CESG502`（`07cf:6101`），`libexword` 在 `text cn` 模式读到 `gy131,ON,0100` / `gy328` / `SW`；`gy328` 不在本地型号表中，仍不能断言对应某台日本 `XD-*`。
- 用户此前进入过的诊断 `VERSION` 画面（照片归档于 `docs/assets/ew-v2800h-version-screen.png`）显示 `MODEL NO.: L338`、`FUNC-KEY: NONE`、`SND: USE`、`OS 01.00 (2007/12/19 14:44)`、`APL 01.00 (2007/12/20 21:20)`、`DATA1 01.00 (2007/12/20 21:23)`，DATA2/3 为空。`L338` 是固件内部编号，和 `libexword` 的 `gy328` 不是同一套编号。
- 已在本机编译出 `build/exword`，并成功把 `ubk.txt` 上传到词典内部存储根目录。首次 UTF-8 版本在词典上显示乱码；已转换为 GBK（`txt/gbk/ubk.txt`）删除旧文件后重传，设备返回 `OK, Success`，目录可见 `*ubk.txt`。实测记录见 [docs/transfer-2026-12-31.md](docs/transfer-2026-12-31.md)。
- 目标是研究这台机器上的文件协议、备份方式和自制软件可能性，而不是直接刷机。

> 结论先行：主机侧向这台机器传输 TXT 已经实际跑通，不需要先进入 TEST MENU。EX-word 上确实存在公开的 add-on homebrew 路线（`dict install` 安装 `.d01`），但公开的 `exword-template`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP` 都面向 DATAPLUS 5/6/7 的 SH4A；本机从 `L338` / `gy328` / 480×320 / 2007 固件看，很可能是更老的 DATAPLUS 3（SH3），不在支持列表，不能直接安装这些 `.d01`。详见 [docs/source-github-homebrew.md](docs/source-github-homebrew.md)。

> **很久以后回来只看一篇：** [docs/final-summary-2026-12-31.md](docs/final-summary-2026-12-31.md) —— 汇总了设备身份、看过的所有网站、实际做成与没做成的事、`library` 模式被拒、测试菜单与 USB 测速、SD 卡实验、自制软件可行性判断，以及以后若继续的路线和仓库地图。

## 先看什么

| 想解决的问题 | 文档 |
| --- | --- |
| 2026-12-31 全部调查总总结（先看这个） | [docs/final-summary-2026-12-31.md](docs/final-summary-2026-12-31.md) |
| 怎么进入隐藏 TEST MENU，进去后先做什么 | [docs/test-menu.md](docs/test-menu.md) |
| `USB CHECK` / `USB SPEED TEST` 实测记录 | [docs/usb-check-speed-test-2026-12-31.md](docs/usb-check-speed-test-2026-12-31.md) |
| `EW-V2800H`、Dataplus 3 和日本型号是什么关系 | [docs/device-identity.md](docs/device-identity.md) |
| PC Watch 2007 年 XD-SW6400 / 13 款新机报道说明了什么 | [docs/source-pcwatch-2007.md](docs/source-pcwatch-2007.md) |
| `5877 Hacking the Ex-Word Dataplus 2` 讲了什么 | [docs/source-wiesmann-5877.md](docs/source-wiesmann-5877.md) |
| 这篇博客到底讲了什么，哪些是正文，哪些是评论 | [docs/source-wiesmann-5987.md](docs/source-wiesmann-5987.md) |
| `27714` 当年怎样在 macOS 编译 `libexword` | [docs/source-wiesmann-27714.md](docs/source-wiesmann-27714.md) |
| `libexword` / `exword_tools` 能做什么，怎样重建和传输 | [docs/protocol-and-tools.md](docs/protocol-and-tools.md) |
| GitHub 上的 homebrew、`RRDMP`、`exword-hardware-dump`、`dictscript` 是什么 | [docs/source-github-homebrew.md](docs/source-github-homebrew.md) |
| 2026-12-31 的 USB、型号和 TXT 上传实测 | [docs/transfer-2026-12-31.md](docs/transfer-2026-12-31.md) |
| 2026-12-31 实测：`library` 模式被固件拒绝，`dict install` 走不通 | [docs/library-mode-rejected-2026-12-31.md](docs/library-mode-rejected-2026-12-31.md) |
| 下一步怎样低风险地推进 | [docs/research-roadmap.md](docs/research-roadmap.md) |

## 当前状态

- 原文快照：`5877`、`5987`、`27714` 和作者 2016 年的 Makefile Gist 都已保存到 `sources/snapshots/`。
- 型号资料快照：已保存到 `sources/snapshots/zol.com.cn/138-137958/param-mobile.html`。
- `5877` 是 Dataplus 2 的前期协议记录，正文和评论都没有 TEST MENU 方法；它不能解释或替代 `5987` 评论里的三键组合。
- `27714` 证明旧 `libexword` 曾用自定义 Makefile 在 macOS 上编译并运行，但作者的老 Dataplus 2 连接失败；本机则已用修好的工作副本成功编译并上传 TXT。
- 本机 `libexword Model`、Sub-model、USB 描述符，以及诊断 `VERSION` 画面的 `L338` / OS / APL / DATA1 版本已记录；**进入 TEST MENU 的按键组合已确认：老机型组合 `Left + Back + Delete + Power`**（`Back + Page-up + Power` 只会弹窗、进不去）。已拍到启动弹窗（`MODEL: L338`，无单独 `BIOS Ver` 字段）、`MANUAL MENU` 完整 12 项、`USB MENU` 6 项与 `FLASH UTILITIES` 6 项（`DATA OUT` / `DATA IN` / `USERAREA COPY` / 格式化）。`USB MENU → 3. Speed Test` 实测会重新枚举为三端点厂商接口但不回应 OBEX，不是安装 / 传输通道。`SERVICE MENU` 是否要密码、SD 卡备份 / `DATA OUT` 实测仍待记录。
- `_GIT_IGNORE__/3rd_repo` 中的第三方源码未改动。
- 旧 `libexword` 原样编译失败的原因已修在 `build/libexword-src`，补丁为 `patches/libexword-modern-macos.patch`，可用 `./tools/build-exword.sh` 重建 `build/exword`。
- `build/exword` 的 `connect text cn`、`model`、`capacity`、`list`、`send`、`delete` 已验证；`get` 大文件、格式化和固件操作未验证且不应贸然使用。
- 中文 TXT 需要先转成 GBK 再上传；UTF-8 直接上传会乱码。
- EX-word 有公开 homebrew 生态：`brain-hackers/exword-template` 的 Hello World、`brijohn/gnuboy-ex`、`ToTo-40417/exword-hardware-dump` 都是通过 `libexword dict install` 安装 `.d01` add-on；但它们都面向 DATAPLUS 5/6/7（SH4A + `libdataplus`）。
- `dictscript/dictscript` 是这批资料里唯一明确区分 **DP3 = SH3** 与 **DP5/6 = SH4A** 的项目：DP3 的 `MEM_dumper` 使用 RAM `0x88000000` / 片上 `0xA5600000`，DP5+ 使用 `0x8C000000` / `0xFD800000`；其 `NOR_dumper` 按 `CASIODICS` header 的 `nor_size` 导出 NOR，并带 `infodp3` / `infdpcn1` 元数据。本机仍未在其型号表中被确认。
- `TheRainbowPhoenix/RRDMP` 是 2026-10 的实验性 ROM32/RAM16 dumper，硬编码 SH4A 地址（RAM `0x8C000000`）、32/16 MiB 大小，README 明确说 CI 能编译不等于实机验证；**不要安装到 `EW-V2800H`**。
- PC Watch 2007-01-22 的 13 款新机发布稿和 2007-02-05 的 `XD-SW6400` 评测已归档：`XD-SW6400` 是 5 型单色 480×320、50MB 内置内存、2×7 号电池、144.5×101.3×17.2mm、约 285g；`EW-V2800H` 的 ZOL 参数是 10MB、144.5×99×14.7mm、250g。两者同属 2007 年 DP3 技术代际，但**不是同模具/同款**。
- 已离线编译出第一个面向 DP3 / SH3 的原生 add-on 实验包 `apps/hello-dp3/build/cn/HDPL3/hello3.d01`：用系统文本 syscall 显示 `Hello, world!`，延时后正常返回菜单。它是真正的 `.d01` 程序，不是 TXT；**尚未安装到实机**，安装前先确认备份/恢复。详见 [docs/native-hello-dp3.md](docs/native-hello-dp3.md)。
- **安装通道被固件堵死**：实机 `connect library cn` 与 `connect library ja` 都返回 `0x50`，词典屏幕提示“该译天下软件不适用本机型”。`dict install` 只能在 library 模式下工作，所以目前无法把 `hello3.d01` 装进 `EW-V2800H`；`text cn` 仍是唯一验证可用的模式。详见 [docs/library-mode-rejected-2026-12-31.md](docs/library-mode-rejected-2026-12-31.md)。

## 安全边界

1. 第一次开机研究只记录 `Model`、`BIOS Ver`、USB 描述符和屏幕菜单名称。
2. 不运行 `OS UPDATE`，不尝试用其他型号的固件恢复。
3. 在确认型号和备份方法之前，不删除密码、不格式化、不写入固件区。
4. `SERVICE MENU` 的备份功能比普通文件传输更接近底层；先确认菜单路径和 SD 卡，再操作。
5. 备份中可能包含用户资料和设备密钥，不要原样公开上传。
6. 不要把面向 DATAPLUS 5/6/7 的 SH4A add-on（`HELLO`、`GNUBY`、`HWDMP`、`RRDMP` 等）安装到很可能是 DP3 / SH3 的 `EW-V2800H`；错误架构的 add-on 可能启动失败、崩溃重启，社区有变砖警告。

## 仓库结构

```text
README.md                              长文版总览（GitHub Pages）
index.html                             同一篇长文的网页版
docs/
  research-index.md                    原详细研究索引
  assets/
    ew-v2800h-version-screen.png
    ew-v2800h-manual-menu.jpg
    ew-v2800h-sub-display-menu.jpg
    ew-v2800h-usb-menu.jpg
    ew-v2800h-pc-link-rejected.jpg
    ew-v2800h-boot-popup.jpg
    ew-v2800h-flash-utilities.jpg
  device-identity.md
  protocol-and-tools.md
  research-roadmap.md
  source-github-homebrew.md
  source-pcwatch-2007.md
  source-wiesmann-5877.md
  source-wiesmann-5987.md
  source-wiesmann-27714.md
  test-menu.md
  transfer-2026-12-31.md
  library-mode-rejected-2026-12-31.md
  usb-check-speed-test-2026-12-31.md
  final-summary-2026-12-31.md
build/
  Makefile
  libexword-src/
  exword
apps/
  hello-dp3/
    src/main.c
    src/syscalls.S
    Makefile
    html/cn/
    build/cn/HDPL3/
patches/
  libexword-modern-macos.patch
sources/
  snapshots/
    gist.github.com/wiesmann/eb481c618e959bdc21b7/
    wiesmann-codiferes.net/archives-5877/
    wiesmann-codiferes.net/archives-5987/
    wiesmann-codiferes.net/archives-27714/
    zol.com.cn/138-137958/
tools/
  build-exword.sh
  inspect-casio-usb.sh
txt/
  ubk.txt
_GIT_IGNORE__/3rd_repo/   # 用户提供的第三方源码，保持原样
```

## Git 忽略规则

以下内容只在本地保留，不进入 Git；克隆仓库后需要重新准备或构建：

- `_GIT_IGNORE__/`：第三方源码和 SH3 工具链（约 111 MB）；
- `build/` 下除 `build/Makefile` 外的内容：`build/exword`、`build/obj/`、`build/libexword-src/`；
- `apps/hello-dp3/` 的生成物：`build/`、`*.d01`、`*.elf`、`*.elf.map`、`*.o`、生成的 `html/cn/*.htm`；
- `.DS_Store`。
