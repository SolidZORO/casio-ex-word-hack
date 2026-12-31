# 协议、工具与构建情况

## 协议一句话

老 Casio Ex-Word 的 USB 接口主要是一套带序号前缀的定制 OBEX，用来列目录、读写文件、管理 SD 卡和安装/删除官方附加词典。它不是标准的 USB 大容量存储，也没有公开的“运行任意可执行文件”命令。

## 两代线索：`5877` 的草案与 `5987` 的 OBEX

Thias 的 `5877` 写得更早，研究对象是 Dataplus 2。他先观察到：

- USB ID `07cf:6101`、Product String `CESG502`，一个 vendor-specific 接口，Bulk IN `0x82`、Bulk OUT `0x01`、Interrupt IN `0x83`；
- 必须先通过 interrupt pipe 发送 request type `0x41`、request value `0x01` 的控制消息激活设备链路；
- 包以 sequence number、packet type 和长度组织，作者当时记下的命令类型形如 `0x8X`，ACK 以 `0xA0` 开头，NACK 以 `0xD0` 开头；
- 他从官方程序流量中辨认出 `_Model`、`_List`、`_Cap`、`_Unlock`、`_CName`、`_CryptKey` 等字符串。

文章末尾后来补上 `Edit: It's OBEX`，指向 `5987`。因此 `5877` 是作者认识 OBEX 之前的中间笔记，不是最终格式规范。特别是原文对命令包写“byte 3 是长度”，对 ACK 又写“byte 2 是长度”，保留这个歧义，不能据此直接写解析器。

对本机的正确用法是：把 `5877` 当作协议演化背景；把 `5987`、`libexword/protocol.txt` 和本地源码当作 OBEX 路线的依据。用户已经成功编译这些 repo 并向 `EW-V2800H` 传过 TXT，所以优先复现那条已走过的路，不必先照 `5877` 重写一套 Dataplus 2 草案协议。

## 本地资料给出的协议轮廓

### 连接模式和区域

`libexword/protocol.txt` 记录了三种模式：

| 模式 | 含义 |
| --- | --- |
| TextLoader | 文本/文件加载 |
| Library | Casio Library，管理附加词典 |
| CDLoader | 光盘/内容加载相关 |

区域字节包括：

| 区域 | 字节 |
| --- | --- |
| 日本 | `0x20` |
| 韩国 | `0x40` |
| 中国 | `0x60` |
| 德国 | `0x80` |
| 西班牙 | `0xa0` |
| 法国 | `0xc0` |
| 俄国 | `0xe0` |

对 `EW-V2800H` 这类中国机型，社区通常会先试中国区域；本机已在 `EW-V2800H` 上实测 `connect text cn` 可用，见 [transfer-2026-12-31.md](transfer-2026-12-31.md)。

### 存储和基本对象

- 内部存储：`/_INTERNAL_00`
- SD 卡：`/_SD_00`
- 型号：`_Model`
- 目录：`_List`
- 容量：`_Cap`
- 删除：`_Remove`
- 格式化 SD：`_SdFormat`
- 认证和加装词典：`_AuthChallenge`、`_AuthInfo`、`_UserId`、`_Unlock`、`_Lock`、`_CName`、`_CryptKey`

### 对“自制软件”的含义

可以实现的主机侧软件：

- 自己写 macOS/Linux 客户端，列目录、读文件、备份文本和用户资料；
- 做协议分析、抓包、格式转换和离线镜像检查；
- 研究 `TextLoader` 的文本格式，做自己的内容打包器；
- 研究附加词典容器和认证流程，做只读分析工具。

关于在词典上运行自制程序，需要区分两件事：

- **`dict install` 确实可以安装 homebrew add-on**：`brain-hackers/exword-template`、`brijohn/gnuboy-ex`、`ToTo-40417/exword-hardware-dump`、`TheRainbowPhoenix/RRDMP` 都把 C 程序编译成 `.d01`，通过 `libexword` 的 `dict install <APPID>` 作为附加内容安装，词典的 add-in 启动器会运行它。`dictscript` 的文档也说明 add-on 通过 `infotgt.htm` 里的 `addin=ON,xxx.d01` 加载。
- **但 `.d01` 不是通用可执行文件**：它绑定 CPU 代际、区域元数据和设备侧运行库。公开的 `exword-template` / `libdataplus` / `gnuboy-ex` / `exword-hardware-dump` / `RRDMP` 都是 DATAPLUS 5/6/7 的 SH4A 产物（`-lsh4a`、framebuffer `0xAC200000`、528×320 RGB565）；而 `dictscript` 把 DATAPLUS 3 标为 SH3，`MEM_dumper` 对 DP3 使用 RAM `0x88000000` / 片上 `0xA5600000`。本机 `EW-V2800H` 很可能是 DP3 / SH3，不能直接安装这些 SH4A `.d01`。

仍然没有证据支持：

- 直接上传裸 ELF/Mach-O/Windows CE 程序并执行；
- 从 SD 卡启动任意可执行文件；
- 通过 OBEX 改写系统分区并运行自制应用；
- 用 `libexword` 替换固件；
- 把 DP5/6/7 的 SH4A add-on 直接用于本机 `EW-V2800H`。

如果目标真的是“在词典上运行自己写的程序”，公开生态已经证明这条路在 EX-word 上存在，但对本机需要先确认 DP3 / SH3 平台、取得可恢复的备份，并找到 DP3 兼容的设备侧库与元数据（`dictscript` 是目前最相关的线索）。详见 [source-github-homebrew.md](source-github-homebrew.md)。

## 本地两个源码库

### `libexword`

位置：`_GIT_IGNORE__/3rd_repo/libexword`

特点：

- C 语言；
- 依赖 `libusb-1.0`、`readline`、`iconv`；
- 提供 `exword` 交互式命令行；
- 支持 `connect`、`disconnect`、`model`、`capacity`、`list`、`get`、`send`、`delete`、`setpath`、`dict` 等命令；
- `models.txt` 记录了 Dataplus 3/4/5 的少量型号和 USB ID；
- `protocol.txt` 是当前最有价值的中文项目协议参考之一。
- `dict` 子命令可用于认证和安装/移除附加内容；社区 homebrew 也用 `dict install <APPID>` 安装 `.d01` add-on。它只负责把文件送进词典，不保证目标 CPU/固件能运行该 add-on。
- 2026-12-31 已在工作副本里修复并编译出 `build/exword`，实际连接 `EW-V2800H` 的 `text cn` 模式并成功上传 TXT；过程见 [transfer-2026-12-31.md](transfer-2026-12-31.md)。

它能做的是文件传输和附加内容管理，不是应用加载器，也不负责校验 add-on 与机型是否匹配。

### `exword_tools`

位置：`_GIT_IGNORE__/3rd_repo/exword_tools`

特点：

- C++ / wxWidgets GUI；
- 包含 `TextLoader`、`Library`、`LibraryInstaller`；
- `TextLoader` 用于上传和删除文本文件；
- `Library` 用于安装和移除附加词典；
- `LibraryInstaller` 用于解包附加词典，历史上需要 Wine 执行 `exword_decrypt.exe`。

它更适合做内容管理和词典安装，不适合作为自制程序运行环境。

## 当前 macOS 环境

本次（2026-12-31）检查结果：

| 项目 | 状态 |
| --- | --- |
| `libusb-1.0` | 已安装，`pkg-config` 版本 1.0.30 |
| `autoconf` | 已安装 |
| `automake` | 已安装 |
| `libtoolize` | 已安装 |
| `readline` | 已安装，8.3.6 |
| `libiconv` | Homebrew 1.18，可用；本次链接使用系统 `libiconv` |
| `wx-config` | 未找到 |
| Casio USB 设备 | 传输时已接入；正常断开后需要重新进入 PC-link 才会再次枚举 |

## 原样编译为什么失败，以及已完成的修复

`libexword` 原件没有改动；所有修改都在 `build/libexword-src` 工作副本里。原样编译的问题分两层：

1. `autogen.sh` 阶段失败：项目使用 `AM_INIT_AUTOMAKE([-Wall -Werror])`，但缺少 `AM_PROG_AR`，新版 automake 把 libtool 警告当成错误。
2. 绕开 autotools、直接用 clang 编译时，又遇到：
   - `obex.c` 定义了 `obex_object_addheader`，但 `obex.h` 没有它的原型；
   - `main.c` 调用了 `dict_reset`，但没有声明；
   - `util.c` 的 Apple 分支依赖已废弃的 Carbon 文件 API；
   - 去掉 Carbon 分支后，`util.c` 缺少 `<unistd.h>`，`read` / `write` / `close` 没有原型。

补丁保存在 `patches/libexword-modern-macos.patch`：

- 在 `obex.h` 补上 `obex_object_addheader` 原型；
- 在 `main.c` 补上 `dict_reset` 原型；
- 在 `util.c` 删除 Apple Carbon 分支，让 Apple 走 Unix 路径，并加入 `<unistd.h>`。

本次没有改 `connect` / `send` 的函数名；在当前包含顺序下它们没有造成编译错误。再用 Homebrew 的 `libusb`、`readline` 和系统 `libiconv` 链接后，得到可运行的 arm64 `build/exword`。实际传输时的二进制 SHA-256 为 `cff5f914b5d11f508dba35398c583ac55b7f81bf7a4a1b584b8b333dbf9d1b4b`。

### 可复现构建

在项目根目录执行：

```sh
./tools/build-exword.sh
```

脚本会在 `build/libexword-src` 不存在时从 `_GIT_IGNORE__/3rd_repo/libexword` 复制原件并应用补丁，然后用 Homebrew 前缀调用 `build/Makefile` 生成 `build/exword`，最后做一次 `help` / `exit` 启动测试。`build/obj` 是中间产物，`build/exword` 是可直接运行的交互工具。

### `27714` 给出的历史 macOS 编译路线

Thias 在 2016-03-06 写了 [Compiling LibExWord on Mac OS X](source-wiesmann-27714.md)。他当时的 autotools `configure` 找不到 MacPorts 安装的库，于是：

1. 安装 `libusb`、`libiconv`、`readline`；
2. 使用他的 30 行左右的自定义 Makefile，而不是继续修 `configure`；
3. 去掉 Apple 宏块里的旧 Carbon 文件 API，让 Unix 实现参与编译；
4. 在 `src` 执行 `make exword`。

他成功编译并运行，程序也能检测到他的旧 Dataplus 2，但连接失败；作者认为那台机器太老、不在支持列表中。用户的结果更进一步：曾用这些 repo 编译出的工具向 `EW-V2800H` 传过 TXT。两者的差别说明老 Dataplus 2 的连接失败不能外推到用户这台机器。

参考这份历史方法时要注意：

- 文章写 `src/util.cc`，本地实际是 `src/util.c`，其中有两处 `#elif defined(__APPLE__) && defined(__MACH__)`；
- Gist Makefile 保存于 `sources/snapshots/gist.github.com/wiesmann/eb481c618e959bdc21b7/Makefile`，硬编码 `/opt/local`，是 MacPorts 路径；本机 Homebrew 的 include/lib 前缀不同；
- 该 Makefile 早于当前系统，不覆盖现有临时构建遇到的隐式声明和 POSIX 命名冲突；
- 只在副本里试验，不改 `_GIT_IGNORE__/3rd_repo`。

`exword_tools` 还依赖 wxWidgets 和 `libexword >= 2.0`；当前没有 `wx-config`，本次没有编译 GUI，只编译了命令行 `exword`。

## 已实际验证的用法

先让词典进入 PC-link / USB 通信模式并接入 macOS，然后在项目根目录启动：

```sh
./build/exword
```

实际成功的会话命令：

```text
connect text cn
model
capacity
list
send /Users/SolidZORO/Sites/casio-ex-word-hack/txt/ubk.txt
list
exit
```

关键输出：

```text
Model: gy131,ON,0100
Sub: gy328
Capabilities: SW
uploading...OK, Success
*ubk.txt
```

注意：

- `connect text cn` 是这次在 `EW-V2800H` 上验证成功的模式和区域；`library` / `cd` 不是文本上传所需。
- 中文 TXT 需要先转成 GBK 再上传：UTF-8 直接上传会在词典上显示乱码；`TextLoader` 按原始字节上传，不做转码。可用 `iconv -f UTF-8 -t GBK txt/ubk.txt > txt/gbk/ubk.txt` 生成设备用文件。
- 上传必须保持同一个进程和同一条连接直到 `OK, Success`。
- `exit` 会发送 OBEX Disconnect，词典可能关闭 USB 链路并从 macOS 消失；下一次使用需要重新进入 PC-link 或重插 USB。
- `list` 的 `*` 前缀表示 Unicode/longname 目录项，不是错误或加密。
- 不要用旧 `exword` 的 `get` 下载大文件：`exword_get_file` 只按单个 body 处理，而协议说明大文件会拆成多个响应包，现有实现不适合 355 KiB 级回读。
- `delete`、`format`、`dict reset` 等写操作不在本次已验证范围内。

### library 模式被本机固件拒绝（2026-12-31 实测）

`connect library cn` 与 `connect library ja` 都返回 `0x50`，词典屏幕提示“该译天下软件不适用本机型”；只有 `connect text cn` 返回 `0x20`。`dict install` / `dict list` 等 add-on 命令要求 library 模式，所以本机走不通 `dict install`。诊断用的响应码打印已并入 `patches/libexword-modern-macos.patch`。完整记录见 [library-mode-rejected-2026-12-31.md](library-mode-rejected-2026-12-31.md)。

## 重要限制

- `models.txt` 没有 `EW-V2800H` 条目；本机实测返回 `gy131,ON,0100` / `gy328` / `SW`，其中 `gy328` 不在本地型号表中。
- 文章里的 USB 描述符是 XD-SW4800 的，不是这台机器的实测结果。
- `5877` 的 USB 描述符来自作者的 Dataplus 2，也不是 `EW-V2800H` 的实测结果；两篇只能证明家族相似性和方法，不能替代本机记录。
- `EW-V2800H` 的实测 USB 描述符是 `07cf:6101`、`CASIO`、`CESG502`；`tools/inspect-casio-usb.sh` 在当前系统上必须读 `ioreg`，因为这次 `system_profiler SPUSBDataType` 没返回设备树。
- 不同区域的连接字节、文件名编码和认证行为可能不同。
- 旧代码默认按日本区域或库模式处理；本机必须用已验证的 `connect text cn` 进行 TXT 上传。
- `library` 模式（add-on 词典安装）在本机被固件拒绝，不要指望 `dict install`；也不要为此去试 `dict reset` 等会删数据的命令。
- 任何写操作都应先有可恢复备份。
