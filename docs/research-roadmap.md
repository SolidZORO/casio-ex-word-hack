# 自制软件研究路线

## 已知基线

- 用户的机器已确认是 `EW-V2800H`，中国市场英汉版；日本国内没有确认的一一对应销售型号。
- 2026-12-31 已在本机复现构建并跑通 TXT 上传：`build/exword` 用 `connect text cn` 连上设备，把 `ubk.txt` 写入 `\_INTERNAL_00\ubk.txt`，设备返回 `OK, Success`，`list` 可见 `*ubk.txt`。首次上传的 UTF-8 版本在词典上显示乱码，随后改用 GBK 版本（`txt/gbk/ubk.txt`），删除旧文件后重传成功。完整记录见 [transfer-2026-12-31.md](transfer-2026-12-31.md)。
- 用户以前也编译过 `libexword` / `exword_tools` 这些 repo 的源码并成功向本机传输 TXT 等文件；这次是在新 macOS 上把那条路重新走通。
- 用户此前确实进入过诊断界面：历史照片 `docs/assets/ew-v2800h-version-screen.png` 显示 `*****<< VERSION >>*****` 页面，`MODEL NO.: L338`、`FUNC-KEY: NONE`、`SND: USE`、`OS 01.00 (2007/12/19 14:44)`、`APL 01.00 (2007/12/20 21:20)`、`DATA1 01.00 (2007/12/20 21:23)`，DATA2/3 为空。2026-12-31 用户确认：`Back + Page-up + Power` 只会弹窗、`Right, Right, Enter` 进不去；**老机型组合 `Left + Back + Delete + Power` 可以进入 TEST MENU**。详见 [test-menu.md](test-menu.md)。测试菜单不是传 TXT 的前置条件。
- 2026-12-31 已拍到测试模式的 `MANUAL MENU` 12 项（含 `7. USB CHECK`、`10. FLASH UTILITIES`、`11. SERVICE MENU`）和 `USB MENU` 6 项。`USB MENU → 3. Speed Test` 会重新枚举为 `07cf:6101` 三端点厂商接口，不回应 OBEX，Bulk IN 无回显；它是工厂 USB 测试模式，不是 TXT 传输或 `.d01` 安装通道。详见 [usb-check-speed-test-2026-12-31.md](usb-check-speed-test-2026-12-31.md)。
- 2026-12-31 已拍到三键启动弹窗：`MODEL : L338`、`OS Ver. 01.00 (2007/12/19 14:44)`、`APL Ver. 01.00 (2007/12/20 21:20)`，没有单独的 `BIOS Ver` 字段。`FLASH UTILITIES` 6 项为 `1. DATA OUT`、`2. DATA IN`、`3. USERAREA COPY(DRV0 -> SD)`、`4. USERAREA COPY(SD -> DRV0)`、`5. TJFS PHYSICAL FORMAT`、`6. FORCE STRONG FORMAT`。按 `l69d` 对同代 XD-SW6400 的记录，`USERAREA COPY(DRV0 -> SD)` 和 `DATA OUT` 只读设备并写 SD，可用来做备份 / dump；其余写回或格式化项不要选。SD 卡规格本机未实测，先参考同代“全尺寸 SD、约 1 GB 上限、FAT、不支持 SDHC”的限制。
- 旧源码在新 macOS / clang 上不能原样编译，但补丁已保存在 `patches/libexword-modern-macos.patch`，`./tools/build-exword.sh` 可重建 `build/exword`。
- 2026-12-31 的 GitHub 调研补充：EX-word 存在公开的 add-on homebrew 路线（`exword-template`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP`），但都面向 DATAPLUS 5/6/7 的 SH4A。`dictscript` 把 DP3 标为 SH3，且 `MEM_dumper` 对 DP3 使用 RAM `0x88000000` / 片上 `0xA5600000`，对 DP5+ 使用 `0x8C000000` / `0xFD800000`。本机 `L338` / `gy328` / 480×320 / 2007 固件很可能属于 DP3 / SH3，因此不能直接安装这些 SH4A `.d01`。详见 [source-github-homebrew.md](source-github-homebrew.md)。

## 目标拆成四层

| 层级 | 目标 | 风险 | 现有基础 |
| --- | --- | --- | --- |
| 1 | 在电脑上读写词典文件、备份 TXT 和用户资料 | 低 | `build/exword` 已实测可连接、列目录、上传 TXT；大文件回读尚未验证 |
| 2 | 做自己的文本/学习内容打包器 | 中 | 已跑通的 TXT 上传路线、`TextLoader` 源码 |
| 3 | 做附加词典安装或容器分析 | 中高 | `Library`、`exword_tools`、认证代码 |
| 4 | 在词典上运行自制代码 | 高 | EX-word 有公开 add-on homebrew（`dict install` 安装 `.d01`）；已依据 `dictscript` 的 DP3 文本 syscall 离线编译出 SH3 原生 `Hello` 实验包 `apps/hello-dp3/build/cn/HDPL3/hello3.d01`，但尚未在 `EW-V2800H` 实机验证 |

建议按 1 → 2 → 3 → 4 推进。只有第 4 层才是通常意义上的“在机器上跑自制软件”。它并非完全没有公开路径，而是公开路径按 CPU 代际分叉：DP5/6/7 的 SH4A 生态不能直接用于很可能是 DP3 / SH3 的 `EW-V2800H`；需要先确认平台并取得备份。

## 阶段 0：找回以前成功过的基线（基本完成）

目标：先恢复已经验证过能工作的工具和记录，不再把精力花在重复试错。

- [x] 确认机身型号是 `EW-V2800H`。
- [x] 用本地 `libexword` 源码重新编译出 `build/exword`，`help` / `exit` 启动测试通过。
- [x] 连接设备后跑通 `model`、`capacity`、`list`、`send`。
- [x] 把 USB Vendor ID、Product ID、Product String 写入 [device-identity.md](device-identity.md)。
- [x] 归档用户此前进入诊断界面的 `VERSION` 画面照片，并记录 `L338` 与 OS/APL/DATA1 版本。
- [x] 复现进入测试模式的按键组合：老机型 `Left + Back + Delete + Power`（用户 2026-12-31 确认）。
- [x] 拍到 `MANUAL MENU` 完整 12 项与 `USB MENU` 6 项，归档到 [test-menu.md](test-menu.md) / [usb-check-speed-test-2026-12-31.md](usb-check-speed-test-2026-12-31.md)。
- [x] 拍到三键启动弹窗与 `FLASH UTILITIES` 完整 6 项，归档到 [device-identity.md](device-identity.md) / [test-menu.md](test-menu.md)。
- [ ] 用一张设备能识别的老 SD 卡跑 `5. SD-Card CHECK`，再按安全顺序尝试 `3. USERAREA COPY(DRV0 -> SD)`、`1. DATA OUT`，把生成文件复制到电脑并记录大小 / SHA-256。
- [ ] 记录 `SERVICE MENU` 是否要求密码；不要猜密码，也不要选格式化 / `DATA IN` / `SD -> DRV0`。
- [ ] 如果还要编译 `exword_tools` GUI，先安装 wxWidgets；当前只构建了命令行 `exword`。

完成标准：找到以前工作过的可执行文件，或能复现旧构建；同时知道当前诊断界面失败发生在“三键启动”“Model 弹窗”还是“右键/回车”阶段。前半部分已完成，`VERSION` 画面已确认存在，但可重复进入的按键组合和 SERVICE MENU 仍待定位。

## 阶段 1：复现 TXT 传输（已完成，待实物确认显示效果）

目标：用已经证明可行、风险最低的文本路线重新建立信心。

- [x] 记录本次文件的类型、编码、换行、文件名和长度：原文件 UTF-8、LF、4320 行、355309 字节；设备实际使用 GBK 版本 `txt/gbk/ubk.txt`、LF、4320 行、238638 字节。
- [x] 用复现出的 `build/exword` 以 `connect text cn` 连接设备。
- [x] 上传 `txt/ubk.txt` 到 `\_INTERNAL_00\ubk.txt`，设备返回 `uploading...OK, Success`，随后 `list` 出现 `*ubk.txt`；发现 UTF-8 乱码后，`delete *ubk.txt` 成功，再上传 GBK 版本成功。
- [ ] 在词典上实际打开 GBK 版 `ubk.txt`，确认能读、中文显示和翻页正常。
- [ ] 再上传一个小文件验证可重复性；不要顺手测试删除、格式化或未知文件格式。

完成标准：至少一份可重复的 TXT 上传，并知道当时使用哪个二进制、哪个参数和哪个输入文件。传输侧已达成；已确认编码要求是 GBK，GBK 版本的显示效果以词典实物为准。

## 阶段 2：恢复构建能力与只读备份（构建已完成，备份待做）

目标：让源码能在当前环境重建，并在写更多东西前有离线副本。

- [x] 参考 `27714` 的 Makefile，把 MacPorts `/opt/local` 路径改成本机 Homebrew 路径，写入 `build/Makefile`。
- [x] 处理 Apple 旧 Carbon 分支和隐式函数声明；补丁在 `patches/libexword-modern-macos.patch`。
- [x] 让新构建通过 `help` / `exit`，并验证 `model`、`capacity`、`list`、`send`。
- [ ] 如果 `SERVICE MENU > BACKUP` 可进入，先确认空 SD 卡并做备份；需要密码就停止。
- [ ] 备份复制到电脑后记录文件大小和 SHA-256。
- [ ] 只离线检查 512 字节型号头和 FAT16 结构，不直接在原卡上修改。

完成标准：能重建工具，并有一份可校验的设备数据备份。重建工具已完成，设备备份仍待做。

## 阶段 3：理解文本和附加词典格式

目标：区分普通文本与加密附加词典，为自制内容工具打基础。

- [ ] 先把 `exword_get_file` 改成支持多 body / 分包响应，再用小文件回读，比较字节并确认编码、换行和元数据变化；当前实现对 355 KiB 的 `ubk.txt` 不安全，不要直接回读。
- [ ] 记录 `TextLoader` 与 `Library` 模式分别发送哪些命令。
- [ ] 研究 `_CName`、`_CryptKey`、`_AuthChallenge` 的调用顺序。
- [ ] 只在电脑上解包和比对附加词典，不把未知容器写入机器。

完成标准：能解释普通 TXT 为什么能传，以及它与加密附加词典、可执行程序的区别。

## 阶段 4：评估真正的自制程序

只有在前三阶段稳定后再做：

- [x] 离线编译出最小 DP3 / SH3 原生 add-on `apps/hello-dp3/build/cn/HDPL3/hello3.d01`：使用 `copy_nand` 同款的 `sys_0x07` / `sys_printxy(0x1b)` / `sys_0x01` 显示 `Hello, world!`，延时后 `return -2` 返回菜单。产物已通过 ELF/SH3、`.d01` 头、syscall 号和 HTML CRLF 静态检查；**未安装到实机**。
- [x] 实测安装通道：`connect library cn` / `connect library ja` 都返回 `0x50`，屏幕提示“该译天下软件不适用本机型”；`dict install` 只在 library 模式下可用 → 通过 USB `dict install` 安装 `.d01` 在本机走不通。见 [library-mode-rejected-2026-12-31.md](library-mode-rejected-2026-12-31.md)。
- [ ] 只有找到替代安装通道（SD 卡、测试菜单、固件层）并确认备份/恢复手段后，才把 `HDPL3` 安装到 `EW-V2800H`，验证显示、停留时间和返回菜单行为。
- [ ] 查找 DP3 按键输入接口（目前没有确认的 syscall，第一版不等待按键）。
- 研究 `ROR UPDATE` / `OS UPDATE` 的文件格式和校验；
- 用 `L338`、`OS 01.00 2007/12/19` 等关键词查找同平台固件、ROM 备份与维修资料，对比同代 Dataplus 的公开 ROM；
- 查找启动链、签名校验、NAND 分区和恢复机制；
- 在模拟器或离线分析中验证，不在唯一一台实物上试错。
- 研究 `dictscript/dictscript`：`MEM_dumper` 的 PVR 分支（`0x10300B00` 为 DP5+，否则为 DP3 的 `0x88000000` / `0xA5600000`）、`NOR_dumper` 的 `CASIODICS` header + `nor_size` 流程、`copy_nand`，以及 `infodp3.htm` / `infdpcn1.htm` 元数据；先离线阅读/重建，不在实物上直接运行未经确认的 `mdump.d01` / `ndump.d01`。
- 明确排除：`RRDMP`（SH4A、RAM 写死 `0x8C000000`、32/16 MiB 硬编码、无 `CASIODICS` 检查、README 说未实机验证）、`exword-hardware-dump`（仅 DP5/6/7 理论目标）、`exword-template` 的 `HELLO`、`gnuboy-ex` 都不能直接装到 `EW-V2800H`。

这一步需要三个前提：

1. 有可恢复的硬件级备份或已知恢复方法（测试菜单的 `SERVICE MENU` / `DATAOUT` 备份，或确认可用的 DP3 add-on dump 路线）；
2. 知道目标固件对应的准确平台和区域（当前推断 DP3 / SH3，待 PVR / 固件备份确认）；
3. 有办法验证失败后的恢复。

当前不满足这些前提，所以不建议直接尝试固件刷写，也不建议安装任何 SH4A `.d01`。主机侧 TXT 工具、格式转换器或词典内容管理器可以继续做，但它们属于“给 Casio 提供内容”，不是“在 Casio 上运行自制程序”。

## 接下来最值得做的三件事

1. 回忆一下当时进入 `VERSION` 画面用了什么按键（是否就是 `5987` 评论里的三键组合），尽量复现并拍下后续菜单。
2. 如果能进入 `MANUAL CHECK` / `SERVICE MENU`，先只读记录菜单项和 `BIOS Ver`，确认 SD 卡状态后再评估 `BACKUP`；不要碰 `OS UPDATE`、格式化或恢复。
3. 在词典上打开 GBK 版 `ubk.txt`，确认能否完整阅读、中文和翻页是否正常；异常时再拿小文件做编码/格式对照。
4. 如果继续研究 homebrew：先读 [source-github-homebrew.md](source-github-homebrew.md) 和 `_GIT_IGNORE__/3rd_repo/dictscript`，把“确认 DP3 / 取得备份”放在“安装任何 add-on”之前。
