# Casio EW-V2800H 调查总结（2026-12-31）

这份文档是 2026-12-31 全部调查的总档案。很久以后回来时，只看这一篇就能知道：这台机器是什么、看过哪些资料、实际做成了什么、哪些路被堵死、为什么暂时无法安装自制软件，以及以后若继续需要从哪里开始。

## 一句话结论

`EW-V2800H` 是一台 2007 年前后的中国市场 EX-word，内部编号 `L338` / `gy328`，大概率属于 **DATAPLUS 3 / SH3** 平台。主机侧可以编译 `libexword` 并用 `text cn` 模式向它传 GBK 编码的 TXT；但**通过 USB 安装自制 `.d01` 程序的 `library` 模式被固件拒绝（响应 `0x50`，屏幕提示“该译天下软件不适用本机型”）**。公开的 EX-word add-on homebrew 全部面向更新的 DATAPLUS 5/6/7（SH4A），不适用于本机；测试菜单和 `USB SPEED TEST` 也不是安装入口。离线编译出的 DP3/SH3 `hello3.d01` 没有可用的安装通道。除非以后走“标准 SD 卡 → `DATA OUT` 备份固件 → 逆向固件 / OS UPDATE → 寻找加载或刷写路径”的固件级路线，否则这台机器目前**无法运行自制 app**。

## 1. 设备身份与关键数字

| 字段 | 实测 / 确认值 | 来源 |
| --- | --- | --- |
| 机身型号 | `EW-V2800H`（中国市场英汉版） | 用户确认 |
| 内部型号 / 诊断 `MODEL NO.` | `L338` | 诊断 `VERSION` 画面、三键启动弹窗 |
| 启动弹窗 | `MODEL : L338`，`OS Ver. 01.00 (2007/12/19 14:44)`，`APL Ver. 01.00 (2007/12/20 21:20)`；**没有单独的 BIOS Ver 字段** | 照片 `docs/assets/ew-v2800h-boot-popup.jpg` |
| `VERSION` 画面 | `FUNC-KEY: NONE`，`SND: USE`，`OS 01.00 2007/12/19 14:44`，`APL 01.00 2007/12/20 21:20`，`DATA1 01.00 2007/12/20 21:23`，DATA2/3 空 | 照片 `docs/assets/ew-v2800h-version-screen.png` |
| `libexword model` | `gy131,ON,0100` | 实机 USB |
| 子型号 | `gy328` | 实机 USB |
| Capabilities | `SW` | 实机 USB |
| 容量输出 | `Capacity: 10485760 / 10485760`（原始输出，约 10 MiB） | 实机 USB |
| USB | `CASIO` / `CESG502`，`07cf:6101`，Full Speed 12 Mb/s | `ioreg` / `libusb` |
| USB 描述符 | 1 配置、1 个 vendor-specific 接口（class `ff`/sub `00`/proto `ff`）；Bulk OUT `0x01` 64 字节、Bulk IN `0x82` 64 字节、Interrupt IN `0x83` 8 字节 interval 2；`bMaxPower 50` | `libusb` 实测 |
| 屏幕 / 内存 / 尺寸 | 5 英寸单色 480×320；10 MB；144.5×99×14.7 mm；约 250 g；SD + USB 1.1；2×7 号电池 | ZOL 第三方参数页 |
| 代际判断 | 很可能 DATAPLUS 3 世代、SH3 平台的中国市场变体 | 型号区间、固件时间、屏幕规格、PC Watch 对比 |

重要修正：它**不是**日本 `XD-SW6400` 的同模具同款。PC Watch 实测 `XD-SW6400` 是 50 MB、144.5×101.3×17.2 mm、约 285 g、`gy355` / `L355`；`EW-V2800H` 是 10 MB、144.5×99×14.7 mm、约 250 g、`gy328` / `L338`。两者同代但不同型号，不能互换固件。

## 2. 看过哪些网站 / 资料

### Thias / wiesmann.codiferes.net

- [archives/5987 — It's OBEX](https://wiesmann.codiferes.net/wordpress/archives/5987)
  - 2010-03-02 发布，是 `5877` 的后续；作者认出 Casio EX-word 的 USB 协议是 OBEX，并给出初始响应 `A0 00 07 11 00 08 00`。
  - 评论区（2010–2012）有大量技术线索：`_Model`、`_List`、`_Cap`、`_Unlock`、`_CName`、`_CryptKey`、上传认证流程、`_INTERNAL_00` / `_SD_00`。
  - 2011-07-14 评论者 `indaejeon` 给出进入隐藏 TEST MENU 的三键方法，2011-07-15 作者 Thias 确认在自己的机器上有效。
  - 2011-08 评论给出 Dataplus 3/4/5 对应 `CASIO PVOS 400 / 500 / 600`（社区 ROM 观察）；`SERVICE MENU > BACKUP` 生成接近 FAT16 的镜像，开头有 512 字节型号信息头；`USERAREA COPY (DRV0 -> SD)` 可按文件复制用户区；`SERVICE MENU` 密码没有公开。
  - 没有固件镜像、没有自制程序加载器、没有 EW-V2800H 实测记录。
  - 本地整理：[source-wiesmann-5987.md](source-wiesmann-5987.md)；快照在 `sources/snapshots/wiesmann-codiferes.net/archives-5987/`。

- [archives/5877 — Hacking the Ex-Word Dataplus 2](https://wiesmann.codiferes.net/wordpress/archives/5877?lang=en)
  - 2010-02-08 发布，研究对象是作者的 Dataplus 2；正文末尾后来补了 `Edit: It's OBEX` 指向 `5987`。
  - 最早记录了 USB 描述符（`07cf:6101`、`CESG502`、Bulk 64 字节、Interrupt 8 字节）、interrupt pipe 上的激活请求（request type `0x41`、value `0x01`）、早期包格式草案和 `_Model` / `_List` / `_Cap` 等命令字符串。
  - 是“还没认出 OBEX 之前”的中间笔记，不是最终协议规范；正文和评论都没有 TEST MENU 内容。
  - 本地整理：[source-wiesmann-5877.md](source-wiesmann-5877.md)。

- [archives/27714 — Compiling LibExWord on Mac OS X](https://wiesmann.codiferes.net/wordpress/archives/27714?lang=en) 与 [配套 Gist Makefile](https://gist.github.com/wiesmann/eb481c618e959bdc21b7)
  - 2016-03-06 发布；作者用约 30 行自定义 Makefile 绕开 autotools，并删掉 `util.c` 里的旧 Carbon 分支，在旧 macOS / MacPorts 上成功编译运行 `exword`。
  - 他当时那台 Dataplus 2 能被检测到但连接失败；这与用户这台 `EW-V2800H` 可以传 TXT 不矛盾。
  - 本地整理：[source-wiesmann-27714.md](source-wiesmann-27714.md)；快照与 Gist Makefile 在 `sources/snapshots/`。

### PC Watch 2007 年报道（用来核对代际和尺寸）

- [2007/0205/jisho011.htm — XD-SW6400 评测](https://pc.watch.impress.co.jp/docs/2007/0205/jisho011.htm)：5 型单色 480×320、50 MB、手写面板、2×7 号电池约 130 小时、144.5×101.3×17.2 mm、约 285 g。
- [2007/0122/casio.htm — 2007 年 13 款新机发布稿](https://pc.watch.impress.co.jp/docs/2007/0122/casio.htm)：全机型 480×320 单色背光、50 MB、SD/USB、手写面板；`XD-SW` 与 `XD-GW` 系列尺寸和定位。
- [2006/0919/jisho006.htm — XD-ST6300 前代评测](https://pc.watch.impress.co.jp/docs/2006/0919/jisho006.htm)：前代 DP2，20 MB、144.5×99.0×20.1 mm、约 250 g。
- 结论：`EW-V2800H` 与 2007 年 DP3 技术代际一致，但 10 MB 内存、尺寸和型号都不同于日本这 13 款；不能写成“完全同模具”或“XD-SW6400 同款”。
- 本地整理：[source-pcwatch-2007.md](source-pcwatch-2007.md)。

### ZOL 参数页

- [wap.zol.com.cn/138/137958/param.html](https://wap.zol.com.cn/138/137958/param.html)：`EW-V2800H（英汉版）`，5 英寸 480×320、10 MB、144.5×99×14.7 mm、250 g、SD 卡、USB 1.1、2×7 号电池。
- 这是第三方数据库，不是 Casio 官方规格书；页面为 GBK/GB18030 编码，已保存快照。

### GitHub：homebrew 与 dump 生态

- [l69d/casio-dataplus-jailbreak](https://github.com/l69d/casio-dataplus-jailbreak)
  - 研究对象是 `XD-SW6400`（DP3，`L355` / `gy355`，50 MB），与 `EW-V2800H` 同代但不同机型。
  - 记录了 DP3 的 `library ja` 可连、`text` / `cd` 模式、文件系统结构、测试菜单、`USB OS update` 探测、`FLASH UTILITYS` 菜单。
  - 关键结论：DP3 没有公开的安装器 / `.d01` 自制程序；`USB OS update` 模式不是 OBEX，bulk 写入可行、读会 stall，喂 33 字节非固件数据后设备显示 `ERROR` 掉线、重启正常（**这是别人机器的实验，本机绝对没有做**）。
  - 它的 `FLASH UTILITYS` 说明：`DATA OUT` 是 Flash → SD 的 dump 路线，`DATA IN` 是危险写回；`USERAREA COPY(DRV0 -> SD)` 只读用户区；`TJFS PHYSICAL FORMAT` / `FORCE STRONG FORMAT` 是格式化，不能碰。
  - 它的 SD 卡约束：全尺寸 SD、约 1 GB 上限、不支持 SDHC、FAT 格式（针对 XD-SW6400）。

- [brain-hackers/exword-template](https://github.com/brain-hackers/exword-template)
  - DATAPLUS 5/6/7（SH4A）add-on 骨架，`src/main.c` 就是真正的程序版 `Hello, world!`；依赖 `devkitSH4` + `libdataplus`，用 `dict install HELLO` 安装。
  - 不适用于 DP3 / SH3。

- [brijohn/gnuboy-ex](https://github.com/brijohn/gnuboy-ex) 与 [brijohn/libdataplus](https://github.com/brijohn/libdataplus)
  - SH4A / DP5+ 生态；`libdataplus` 硬编码 framebuffer `0xAC200000`、528×320 RGB565、`include/sh4a/`。
  - `gnuboy-ex` 是 Game Boy Color 模拟器 add-on，社区已有“能安装但启动失败/崩溃”的案例和变砖警告。

- [ToTo-40417/exword-hardware-dump](https://github.com/ToTo-40417/exword-hardware-dump)
  - 理论目标 DP5/6/7，实测仅 `XD-B4800`（DP6）与 `XD-N6500`（DP7）。
  - 是硬件诊断 add-on（读 PVR/PRR/FRQCR、测时钟、分块内存测试），**不是固件/RAM dump 工具**；结果写内部存储 `HWDMP/_USER/HWINFO.TXT`。
  - 对 `EW-V2800H` 不适用。

- [TheRainbowPhoenix/RRDMP](https://github.com/TheRainbowPhoenix/RRDMP)
  - 实验性 ROM32 / RAM16 → SD dumper add-on；SH4A 构建，硬编码 `0x80000000` 32 MiB ROM、`0x8C000000` 16 MiB RAM，不检查 `CASIODICS` header。
  - README 明确说 CI 能编译不等于实机验证；高地址读取可能 fault / 有 MMIO 副作用。
  - 对 DP3 / SH3 的 `EW-V2800H` 不能使用，也不要安装。

- [dictscript/dictscript](https://github.com/dictscript/dictscript)
  - 这批资料里唯一明确区分 **DP3 = SH3** 与 **DP5/6 = SH4A** 的项目。
  - `MEM_dumper`：DP3 使用 RAM `0x88000000` / 片上 `0xA5600000`；DP5+ 使用 `0x8C000000` / `0xFD800000`。
  - `NOR_dumper`：在 `0x8000FF80` / `0x8001FF80` 找 `CASIODICS` header，按 header 中的 `nor_size` 导出 NOR，不写死 32 MiB。
  - add-on 元数据：日文 `infodp3.htm` / `infogt3.htm`，中文 `infdpcn1.htm` / `infgtcn1.htm`；与 DP5+ 的 `infodp5` / `infdpcn3` 不同。
  - `docs/model-and-addon-list.md` 有 `EW-V2800H` 行但字段全空；项目本身也没有在 `EW-V2800H` / `gy328` / `L338` 上实测过。
  - 这是未来若继续研究 DP3 时最相关的 upstream，但其中 `mdump.d01` / `ndump.d01` 不能在唯一实物上贸然安装。

- [brijohn/libexword](https://github.com/brijohn/libexword) 的 `2.0-dev` 型号表：保存了 DP2–DP7 的 `models.txt` 快照；不含 `EW-V2800H`、`gy328`、`L338`。

### Brain Hackers Scrapbox 与其他检索

- `EX-word テストモードの機能一覧`（Brain Hackers Scrapbox）：以 DATAPLUS 8 `CY606` 为参考列出测试菜单功能（`MANUAL CHECK`、`USB CHECK`、`FLASH UTILITYS`、`SERVICE MENU` 密码保护等）；页面 403 自动化抓取，只作为背景参考，不能当作 `L338` 的操作说明。
- 对 `USB SPEED TEST`、`Factory Test`、`LoopBack Test`、`Change DD Reset Time`、`Projector Link Test`、`USB Loopback packet Test` 做过公开检索，没有找到 Casio 的具体协议说明。
- 用户之前贴过的 eBay / 百度百科 / Shopee 文案声称 `EW-V2800H` 与日本 `XD-SW` “模具完全同源 / 完全对应”；经 PC Watch 规格核对，这个说法不成立（尺寸、重量、内存、型号都不同）。

## 3. 实际做了什么

### 3.1 重新编译并验证 `libexword`

- 原始 `_GIT_IGNORE__/3rd_repo/libexword` 保持原样；工作副本在 `build/libexword-src`。
- 补丁 `patches/libexword-modern-macos.patch` 修复了现代 macOS / clang 下的问题：`obex_object_addheader` 原型、`dict_reset` 原型、`util.c` 移除失效 Carbon 分支并补 `<unistd.h>`，另外加入 `connect` 失败响应码打印。
- 使用 Homebrew `libusb 1.0.30`、`readline 8.3.6`、系统 `libiconv` 链接；`./tools/build-exword.sh` 可一键重建 `build/exword`（arm64 Mach-O）。
- 实测成功的命令：`connect text cn`、`model`、`capacity`、`list`、`send`、`delete`。`get` 大文件未验证（旧实现只按单个 body 处理，355 KiB 级回读不安全）。

### 3.2 实际上传 TXT（并解决编码问题）

- 首次上传 `txt/ubk.txt`（UTF-8、355,309 字节、4320 行）到 `\_INTERNAL_00\ubk.txt`，设备返回 `uploading...OK, Success`，`list` 出现 `*ubk.txt`。
- 用户在词典上打开发现乱码；`TextLoader` 按原始字节上传，不做转码。
- 转码：`iconv -f UTF-8 -t GBK txt/ubk.txt > txt/gbk/ubk.txt`。GB2312 在第 70 行转换失败（原文有 GB2312 之外字符），GBK 完整转换成功；GBK 版 238,638 字节、4320 行、LF，往返校验与原文一致。
- 同一会话里 `delete *ubk.txt` → `send .../txt/gbk/ubk.txt`，设备返回 `deleting file...OK, Success`、`uploading...OK, Success`，`list` 再次出现 `*ubk.txt`。
- 结论：**主机侧 TXT 路线完全可用**；中文 TXT 必须用 GBK，UTF-8 会乱码。

### 3.3 尝试安装自制程序：library 模式被拒

- `connect library cn`：响应 `0x50`；`connect library ja`：响应 `0x50`。屏幕提示“该译天下软件不适用本机型 / 按[输入]键，关闭该窗口”。
- `connect text cn` 正常响应 `0x20`。
- `libexword` 的 `dict install` / `dict list` 等命令要求 `library` 模式；因此本机无法通过 `dict install` 安装 `.d01`。
- 对比：日本 `XD-SW6400`（DP3）能连 `library ja`，中国 `EV-SP2900`（DP4）能连 `library cn`；所以 `0x50` 是 `EW-V2800H` / `L338` 固件自己的限制，很可能这台机型只带 TextLoader，不带附加词典（Library）功能。
- 没有执行 `dict install`、`dict reset`、`dict auth`、`format`、`delete`、`OS UPDATE` 或任何固件写入。

### 3.4 离线编译真正的 DP3 / SH3 原生 `Hello World`

- 依据 `dictscript` 的 `copy_nand`：使用 DP3 系统文本 syscall `0x07`（准备/清屏）、`0x1b`（`sys_printxy`）、`0x01`（刷新区域）；字体参数与 `copy_nand` 一致。
- 工具链：旧版 devkitPro SH3 工具链，`-mb -m3 -mexword -mrenesas`，`-nostdlib`，入口 `0x70000080`，ROM/RAM 起点与 add-on 约定一致。
- 产物：`apps/hello-dp3/build/cn/HDPL3/hello3.d01`，660 字节，`CASIODICPLUGIN10` 头，模块名 `hello3`，APPID `HDPL3`；静态检查通过（ELF32 SH3 大端、syscall 号、字符串、HTML CRLF、`infdpcn1` 元数据）。
- 程序行为：显示 `Hello, world!` / `Native DP3 / SH3 add-on` / `Returning to menu...`，忙等约几秒后 `return -2` 返回菜单。
- **没有安装到实机**。因为 library 模式被拒，安装通道不存在；而且未来若找到通道，还要先修 `libexword` `dict.c` 的 64 位 `long` `_crypt()` 越界问题，并先做好备份/恢复。

### 3.5 进入隐藏 TEST MENU 并记录完整菜单

- 有效组合（老机型）：关机 → 按住 `Left + Back + Delete + Power` 约 5 秒 → 出现启动弹窗 → 松开 → `Right, Right, Enter` → 进入 TEST MENU。
- `Back + Page-up + Power`（`5987` 评论里较新型号的组合）在这台机器上只会弹出 Model 小窗，之后 `Right, Right, Enter` 进不去。
- 启动弹窗：`MODEL : L338`、`OS Ver. 01.00 2007/12/19 14:44`、`APL Ver. 01.00 2007/12/20 21:20`；没有单独 `BIOS Ver`。
- `MANUAL MENU` 完整 12 项（英文菜单）：
  1. `DISPLAY CHECK`
  2. `MEMORY CHECK`
  3. `FLASH CHECK`
  4. `INPUT CHECK`
  5. `SD-Card CHECK`
  6. `AUDIO CHECK`
  7. `USB CHECK`
  8. `OTHERS CHECK`
  9. `BACK LIGHT CHECK`
  10. `FLASH UTILITIES`
  11. `SERVICE MENU`
  12. `FULL RESET (CONFIG & DICS)`
- `1. DISPLAY CHECK` → `SUB DISPLAY MENU`：`1. MENU-1` … `5. MENU-5`；选中 `MENU-5` 时副屏显示日文 `手書きパネル コントラスト設定`（至少部分复用日版显示测试）。
- `7. USB CHECK` → `USB MENU`：
  1. `Factory Test`
  2. `LoopBack Test`
  3. `Speed Test`
  4. `Change DD Reset Time (Now= NONE)`
  5. `USB Loopback packet Test`
  6. `Projector Link Test`
- `10. FLASH UTILITIES`（照片 `docs/assets/ew-v2800h-flash-utilities.jpg`）：
  1. `DATA OUT` — Flash → SD，只读设备写 SD，是固件 dump 路线（需可用 SD 卡）
  2. `DATA IN` — 写回 Flash，☠️ 没有校验过的镜像绝不选择
  3. `USERAREA COPY(DRV0 -> SD)` — 只读用户区复制到 SD，建议先做它验证 SD 链路
  4. `USERAREA COPY(SD -> DRV0)` — 用 SD 覆盖用户区，没备份前不要选
  5. `TJFS PHYSICAL FORMAT` — ☠️ 物理格式化内部 TJFS 文件系统，不要选
  6. `FORCE STRONG FORMAT` — ☠️ 强制格式化，不要选
- `11. SERVICE MENU`：**没有进入 / 没有记录是否要求密码**；以后若要试，只记录是否弹密码，不猜密码、不选写操作。
- `12. FULL RESET (CONFIG & DICS)`：会清配置和词典数据，绝对不要选。

### 3.6 `USB SPEED TEST` 实测

- 进入 `USB MENU → 3. Speed Test` 后，设备重新枚举，但 USB 身份仍是 `CASIO CESG502`（`07cf:6101`）、Full Speed 12 Mb/s、接口 class `ff`、三端点（Bulk OUT `0x01` / Bulk IN `0x82` / Interrupt IN `0x83`），与普通 PC-link 描述符相同。
- 用 `build/exword` 发送 11 字节 OBEX `connect text cn` 到 Bulk OUT `0x01`：写入成功，但等 6 秒 / 20 秒都没有响应。
- 直接读 Bulk IN `0x82`：没有有效数据，只有约每 500 ms 一次的 0 字节完成或超时；Interrupt IN `0x83` 也没有有效负载。
- 写入 64 字节递增测试图案 `0x40..0x7f`：Bulk OUT 接受 64 字节，但 Bulk IN 没有回显、没有相同图案。
- 探测后设备一度仍在 USB 上，后来再做一次 6 秒 OBEX 探测并超时中止后从 macOS 消失；重新进入所需模式即可，没有造成变砖。
- 结论：`USB SPEED TEST` 是工厂/维修用的 USB 测试模式，不是 PC-link / TextLoader / Library，不回应 OBEX，不能传 TXT，也不能装 `.d01`。其余 `Factory Test` / `LoopBack Test` / `USB Loopback packet Test` 协议未知，没有继续灌数据；`Projector Link Test` 对本机无意义；`Change DD Reset Time` 没有改值。

### 3.7 SD 卡备份尝试：8GB TF 卡（SDHC）失败

- 用户插入 8GB TF 卡 + SD 卡套。Mac 读卡器检查正常：卷名 `8GV1`，8.0 GB，MBR，FAT32，可读写。
- 设备提示格式化，但多次尝试都格式化失败。
- 用户授权后，在 Mac 上把它重新分区为：MBR、`DOS_FAT_16`、卷名 `CASIO1G`、1.0 GB 分区 + 约 7.0 GB 未分配；已安全弹出。
- 插回 `EW-V2800H` 后，设备仍提示“格式化不正确”。
- 结论：8GB TF 按规范是 **SDHC（SD 2.0）**；2007 年 DP3 机型（同代 XD-SW6400 已确认约 1GB 上限、不支持 SDHC）只支持标准 SD（SD 1.x，≤2GB，很多机型实际只保证 ≤1GB）。即使缩小到 1GB FAT16 仍失败，说明是 SDHC 协议 / 控制器不兼容，不是文件系统问题。这张卡放弃用于本机；未来需要真正的标准 SD 卡（非 SDHC/SDXC，512MB / 1GB / 2GB，最好 1GB，FAT16；尽量不用 TF 卡套）。
- 注意：`FLASH UTILITIES` 里的 `TJFS PHYSICAL FORMAT` / `FORCE STRONG FORMAT` 格式化的是词典内部文件系统，不是 SD 卡，不能用它们来“修 SD 卡”。

## 4. 做成 / 没做成

### 已经做成

- 在现代 macOS 上从源码重建 `libexword`（`build/exword`），并验证 `text cn` 的 `model` / `capacity` / `list` / `send` / `delete`。
- 实际上传 `ubk.txt`，确认中文 TXT 必须使用 GBK（不是 UTF-8，也不是所有字符都能用 GB2312）。
- 确认本机内部型号 `L338`、子型号 `gy328`、USB `07cf:6101`、Full Speed、三端点布局。
- 找到并复现老机型 TEST MENU 组合键；拍到启动弹窗、`VERSION` 画面、`MANUAL MENU`、`SUB DISPLAY MENU`、`USB MENU`、`FLASH UTILITIES` 照片。
- 完成 `USB SPEED TEST` 的 USB 描述符 / OBEX / 回显探测，确认它不是安装通道。
- 离线编译出真正的 DP3/SH3 原生 add-on `apps/hello-dp3/build/cn/HDPL3/hello3.d01`（660 字节，未安装）。
- 排除了 SH4A / DP5+ 的 `exword-template`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP` 直接用于本机的可能，并写清原因。
- 完成 8GB SDHC 卡的兼容性实验，确认本机不接受 SDHC（即使 1GB FAT16 也不行）。
- 所有网页原文快照、照片、源码、补丁、文档都保存在本仓库。

### 没有做成 / 仍然缺失

- **无法安装 `.d01`**：`connect library cn` / `ja` 都返回 `0x50`，屏幕提示“该译天下软件不适用本机型”；`dict install` 只在 library 模式可用。
- **无法运行自制 app**：`hello3.d01` 只完成离线编译和静态检查，没有任何安装通道；没有在实机验证过显示或返回行为。
- **没有固件备份**：`DATA OUT` 没有执行（没有可用 SD 卡）；`SERVICE MENU` 没有进入；没有做硬件级 dump。
- **没有研究出 OS UPDATE 格式**：没有选择 `OS UPDATE`，没有刷写任何东西；也没有固件镜像。
- **没有确认本机 PVR / 内存映射 / add-in 加载路径**：`L338` / `gy328` 不在任何公开型号表里；DP3/SH3 判断来自型号区间、固件时间、屏幕规格和 `dictscript` 的 DP3 分支，不是本机 PVR 实测。
- **`SERVICE MENU` 是否要密码未知**；`FLASH UTILITIES` 的 `DATA OUT` / `USERAREA COPY` 实际输出文件格式未验证。
- **`get` 大文件回读**没有验证；旧 `libexword` 的实现不适合 355 KiB 级回读。
- **`exword_tools` GUI** 没有编译（缺 wxWidgets）。

## 5. 为什么现在装不了自制软件（诚实评估）

公开资料证明 EX-word 存在 add-on homebrew 路线，但它按硬件代际分叉：

| 代际 | CPU | 公开工具 / 库 | 本机情况 |
| --- | --- | --- | --- |
| DATAPLUS 5/6/7 | SH4A | `exword-template`、`libdataplus`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP` | 架构不同，不能装 |
| DATAPLUS 3 | SH3 | `dictscript` 有 DP3 地址分支和 `infodp3` 元数据，但没有实机验证的通用加载器 | `EW-V2800H` 大概率在此列；`library` 被固件拒绝 |

要在 `EW-V2800H` 上真正显示自制程序的 `Hello, world!`，至少需要同时满足三件事：

1. **可恢复的备份**：标准 SD 卡 → `SD-Card CHECK` → `USERAREA COPY(DRV0 -> SD)` → `DATA OUT` 拿到固件镜像，或做硬件级 flash dump；
2. **安装 / 加载通道**：解决 `library` 模式被拒的问题——可能需要利用 `text` 模式写目录（风险低但大概率没有 add-in 启动器）、固件漏洞、修改固件，或研究 `OS UPDATE` / `DATA IN` 的可写回格式与签名；
3. **与固件匹配的运行环境**：确认 PVR、内存布局、DP3 的 add-in 启动路径，并修复 `libexword` `dict.c` 的 64 位 `_crypt()` 问题，才可能把 `hello3.d01` 安全送进设备并验证。

目前第 1 项缺卡、第 2 项被固件拒绝且没有公开绕过方法、第 3 项没有实机验证。也就是说，**不是“再试一个命令”就能解决，而是需要完整的固件逆向 / 漏洞研究或硬件 dump**；公开没有先例，工作量很大且风险高。以这台唯一的实物为目标，暂时停手是合理的。

## 6. 如果很久以后回来，先看这里

### 安全边界（任何时候都不要做）

- 不要选 `MANUAL MENU → 12. FULL RESET (CONFIG & DICS)`；
- 不要选 `FLASH UTILITIES → DATA IN`、`USERAREA COPY(SD -> DRV0)`、`TJFS PHYSICAL FORMAT`、`FORCE STRONG FORMAT`；
- 不要在没备份、没镜像、没恢复方案时选择 `OS UPDATE`（SD 或 USB）；
- 不要把任何 SH4A / DP5+ 的 `.d01`（`HELLO`、`GNUBY`、`HWDMP`、`RRDMP`、`mdump` / `ndump` 等）装到本机；
- 不要运行 `dict reset`、`format`、未知的 `delete`；
- 不要在 `SERVICE MENU` 猜密码或反复试错；
- 备份可能包含用户资料和词典版权内容，不要原样公开上传。

### 若以后想继续（按风险从低到高）

1. **主机侧内容工具**：继续用 `build/exword` 的 `connect text cn` 管理 GBK TXT；这是已经验证可用的部分。
2. **标准 SD 卡备份**：买 512MB / 1GB / 2GB 标准 SD（非 SDHC/SDXC，FAT16，最好 1GB、全尺寸）→ `MANUAL MENU → 5. SD-Card CHECK` → `3. USERAREA COPY(DRV0 -> SD)` → 卡插 Mac 检查文件 / SHA-256 → 再做 `1. DATA OUT`。拿到 dump 后先离线分析大小、头、熵、字符串，不要急着写回。
3. **SERVICE MENU**：只记录是否要求密码、能看到哪些条目；不要改设置。
4. **固件 / OS UPDATE 研究**：先有 dump 和可恢复手段，再离线研究 `OS UPDATE` 镜像格式、校验、签名；不要在实物上试未知镜像。
5. **DP3 add-on 研究**：离线读 `_GIT_IGNORE__/3rd_repo/dictscript` 的 `MEM_dumper` / `NOR_dumper` / `copy_nand` 和 `infodp3` / `infdpcn1` 元数据；确认 `EW-V2800H` 的 PVR 和内存布局；修复 `libexword` 的 `_crypt()`；只有在有备份和恢复验证后才考虑安装 `hello3.d01`。
6. **硬件路线**：拆机 chip clip / JTAG 读 Flash，再研究 PVOS 400 启动链；公开没有 DP3 先例，风险最高。

### 快速复现命令

```sh
cd /Users/SolidZORO/Sites/casio-ex-word-hack

# 重建 libexword / build/exword
./tools/build-exword.sh

# 词典进入 PC-link 后
./build/exword
```

交互命令：

```text
connect text cn
model
capacity
list
send /Users/SolidZORO/Sites/casio-ex-word-hack/txt/gbk/ubk.txt
list
exit
```

转换中文 TXT：

```sh
iconv -f UTF-8 -t GBK txt/ubk.txt > txt/gbk/ubk.txt
```

重建离线 DP3 add-on：

```sh
cd apps/hello-dp3
make
```

## 7. 仓库地图

```text
README.md                              长文版总览（与 index.html 同内容）
index.html                             同一篇长文的网页版
docs/
  research-index.md                    原详细研究索引
  final-summary-2026-12-31.md          本文（总档案）
  device-identity.md                   型号、VERSION、启动弹窗、代际判断
  test-menu.md                         进入 TEST MENU、完整菜单、FLASH UTILITIES 风险
  usb-check-speed-test-2026-12-31.md   USB MENU、Speed Test 探测、SD 卡实验
  transfer-2026-12-31.md               libexword 构建与 TXT 上传（UTF-8 → GBK）
  library-mode-rejected-2026-12-31.md  library 模式 0x50 被拒，dict install 走不通
  native-hello-dp3.md                  DP3 / SH3 hello3.d01 的实现与未安装状态
  protocol-and-tools.md                OBEX 协议、libexword、exword_tools
  source-wiesmann-5987.md              It's OBEX 整理
  source-wiesmann-5877.md              Dataplus 2 协议考古
  source-wiesmann-27714.md             macOS 编译 libexword 历史
  source-pcwatch-2007.md               2007 年 XD-SW6400 / 13 款新机对照
  source-github-homebrew.md            GitHub homebrew / dump 工具评估
  research-roadmap.md                  分阶段研究路线
  assets/                              本机屏幕照片（VERSION、启动弹窗、MANUAL MENU、USB MENU、FLASH UTILITIES 等）
build/
  exword                               当前可用的 arm64 libexword 命令行工具
  libexword-src/                       已打补丁的工作副本
  Makefile / obj/
patches/
  libexword-modern-macos.patch         现代 macOS 修复补丁
apps/
  hello-dp3/                           离线 DP3/SH3 Hello add-on
    src/main.c, src/syscalls.S
    build/cn/HDPL3/hello3.d01          660 字节产物，未安装
tools/
  build-exword.sh                      重建 build/exword
  inspect-casio-usb.sh                 查看 ioreg 中的 CESG502
sources/
  snapshots/                           博客、Gist、PC Watch、ZOL、GitHub models.txt 快照
  README.md                            快照来源、URL、SHA-256 清单
txt/
  ubk.txt                              原始 UTF-8
  gbk/ubk.txt                          已上传到设备的 GBK 版本
_GIT_IGNORE__/3rd_repo/                用户提供的第三方源码，保持原样
```

## 8. 最后已知状态（2026-12-31 结束时）

- 设备没有被刷写、没有被格式化、没有安装任何 `.d01`；系统文件没有被修改。
- 词典内部存储 `\_INTERNAL_00\ubk.txt` 是 GBK 版本；旧 UTF-8 版本已删除并替换。
- 测试菜单只做了只读观察和 `USB SPEED TEST` 的最小 USB 探测（写入 11 字节 OBEX connect 和 64 字节测试图案，无固件写入）；探测后设备曾从 USB 消失，重新进入所需模式即可。
- SD 卡（8GB TF + SD 卡套）当前被重新分区为 MBR / 1GB FAT16 `CASIO1G` + 7GB 未分配，已从 Mac 弹出；因 SDHC 不兼容不能用于本机，可重新格式化作普通 8GB 卡使用。
- 当前没有 USB 连接；`SERVICE MENU` 未进入；`DATA OUT` 未执行；`hello3.d01` 未安装。
- 主机侧 TXT 传输工具 `build/exword` 仍然可用；未来只要设备进入 `PC链接` 就能继续传 GBK TXT。
