# 原文标注：Compiling LibExWord on Mac OS X（archives/27714）

## 归档信息

| 字段 | 值 |
| --- | --- |
| 标题 | Compiling LibExWord on Mac OS X |
| 作者 | Thias |
| 发布日期 | 2016-03-06T17:55:10+00:00 |
| 页面修改时间 | 2016-03-06T17:55:10+00:00 |
| 原始 URL | https://wiesmann.codiferes.net/wordpress/archives/27714?lang=en |
| 规范 URL | https://wiesmann.codiferes.net/wordpress/archives/27714 |
| 抓取时间 | 2026-12-31T06:52:08Z |
| 原始快照 | `sources/snapshots/wiesmann-codiferes.net/archives-27714/page.html` |
| 快照大小 | 139305 字节 |
| 快照 SHA-256 | `27fa87c75ace8ab31e88e2065893eba618caf38f40df551f3b7a4391758bbda0` |

配套 Makefile 也已保存：

| 字段 | 值 |
| --- | --- |
| Gist | https://gist.github.com/wiesmann/eb481c618e959bdc21b7 |
| Raw URL | https://gist.githubusercontent.com/wiesmann/eb481c618e959bdc21b7/raw/Makefile |
| 描述 | libexword – Mac OS X Makefile |
| 创建时间 | 2016-03-06T16:47:15Z |
| 本地文件 | `sources/snapshots/gist.github.com/wiesmann/eb481c618e959bdc21b7/Makefile` |
| 大小 / SHA-256 | 518 字节 / `c31288e16b52b821d52579c216e3afeea3d5e542e25cb4e2f256d63b6cafbc32` |

## 作者解决了什么

作者在旧 Dataplus 2 上一直连不上词典。后来发现 `libexword` 似乎已经解决了协议问题，但它的 autotools `configure` 在当时的 macOS 上找不到 MacPorts 安装的依赖。作者没有继续修 `configure`，而是写了一个约 30 行的 Makefile，并成功编译、运行了 `exword`。

这篇文章证明：**旧版 `libexword` 在 macOS 上并非不可编译；绕开 autotools、手工指定依赖路径是一条真实走通过的路线。**

## 文章步骤

1. 安装 Xcode developer tools。
2. 安装 MacPorts。
3. 安装 `libusb`、`libiconv`、`readline`。
4. 下载 `libexword` 源码。
5. 把作者的 `Makefile` 放进 `src` 目录。
6. 编辑 `src/util.cc`，删掉所有由 `defined(__APPLE__) && defined(__MACH__)` 保护的宏块；作者解释这些块依赖早已废弃的 Carbon 文件 API，Unix 实现可以工作。
7. 在 `src` 目录执行 `make exword`。

## 与当前本地源码的差异

- 文章写的是 `src/util.cc`；本地 `_GIT_IGNORE__/3rd_repo/libexword/src/` 中实际文件是 `util.c`，且确实有两处 `#elif defined(__APPLE__) && defined(__MACH__)`。
- 作者 Gist Makefile 硬编码了 MacPorts 的 `/opt/local/include`、`/opt/local/lib` 和 `-liconv -lreadline -lusb-1.0`。当前机器用 Homebrew，路径和 pkg-config 参数不能照抄，需要按本机实际前缀改写。
- Gist 写于 2016 年，早于当前 macOS 27 / 新 clang。它没有覆盖当前副本在临时测试里遇到的隐式函数声明、`connect`/`send` 与 POSIX 冲突等问题，所以它是有价值的历史参考，不是今天直接复制即可成功的保证。

## 作者的结果与用户的结果不同

文章最后明确说：`exword` 虽然能编译、能运行，也能在 USB 上检测到作者的词典，但连接失败；作者认为原因是那台 Dataplus 2 太旧，不在支持列表里。

用户则报告：以前编译过这些 repo 的源码，并能向自己的 `EW-V2800H` 传输 TXT。两者并不矛盾：

- 作者测试的是更老的 Dataplus 2，失败点是设备连接；
- 用户的是中国市场 `EW-V2800H`，曾走到真实文件传输；
- 因而对当前项目，最值得优先恢复的是用户以前成功过的本地源码/可执行文件/编译环境，而不是从作者的 Dataplus 2 结果推断这台机器也不行。

## 这篇文章在本次移植中的用法（已完成）

1. 参考 Gist Makefile 的独立构建思路，把 MacPorts 路径改成本机 Homebrew 路径，落在 `build/Makefile`。
2. 把旧 Carbon 分支和函数原型问题作为移植工作逐项处理，补丁保存为 `patches/libexword-modern-macos.patch`，没有改 `_GIT_IGNORE__/3rd_repo` 原件。
3. 先验证 `help` / `exit` 和连接后的只读 `model`、`capacity`、`list`，再复现 TXT 上传。
4. 结果：`build/exword` 已成功向 `EW-V2800H` 上传 `txt/ubk.txt`，设备返回 `OK, Success`；记录见 [transfer-2026-12-31.md](transfer-2026-12-31.md)。`exword_tools` GUI 因缺少 wxWidgets 未编译，旧可执行文件也不再是必需项。
