# 原文标注：Hacking the Ex-Word Dataplus 2（archives/5877）

## 归档信息

| 字段 | 值 |
| --- | --- |
| 标题 | Hacking the Ex-Word Dataplus 2 |
| 作者 | Thias |
| 发布日期 | 2010-02-08T05:00:51+00:00 |
| 页面修改时间 | 2022-08-26T06:53:39+00:00 |
| 原始 URL | https://wiesmann.codiferes.net/wordpress/archives/5877?lang=en |
| 规范 URL | https://wiesmann.codiferes.net/wordpress/archives/5877 |
| 抓取时间 | 2026-12-31T06:52:08Z |
| 原始快照 | `sources/snapshots/wiesmann-codiferes.net/archives-5877/page.html` |
| 快照大小 | 152414 字节 |
| 快照 SHA-256 | `0960b763fdb9d59cd0ca71343eb7845b9239b8ad4f7cc91503d3cb1a76328256` |

快照保存了正文、评论、导航和脚本。以下区分文章明确观察到的内容、作者当时的推测，以及对 `EW-V2800H` 的含义。

## 这篇在时间线上的位置

这是 `5987 It's OBEX` 的前一篇。作者研究的是一台 **Dataplus 2**（其博客另一篇 `193` 标注型号为 `XD-LP7200`）。他在 2010-02-08 先按自定义包格式记录 USB 通信，正文末尾后来补了 `Edit: It's OBEX`，说明一个月后的 `5987` 才是对同一协议更完整的识别。

因此：

- `5877` 是协议考古的起点，不是最终协议规范；
- 它记录的是 Dataplus 2 与当时官方 Windows 软件的行为；
- 它不是 `EW-V2800H` 的实测报告；
- 正文和全部评论里都没有 `TEST MENU`、`go-back`、`BIOS Ver` 或三键组合的说明。

## USB 层观察

作者抓到的 Dataplus 2 描述符：

| 字段 | 值 |
| --- | --- |
| Vendor ID / Product ID | `07cf:6101` |
| Manufacturer String | `CASIO COMPUTER CO., LTD.` |
| Product String | `CESG502` |
| Interface | 单个 vendor-specific 接口，Class `255` |
| Bulk IN | `0x82`，最大包 64 |
| Bulk OUT | `0x01`，最大包 64 |
| Interrupt IN | `0x83`，最大包 8 |

设备不是 USB 大容量存储，不能当普通 U 盘挂载。`CESG502` 也是 Casio 其他 USB 设备使用的 Windows 驱动名称。

作者试过 `xfer9860`，它能在当时的 macOS 上编译运行，但词典报旧协议不受支持，并要求切换到 2.0。作者用 USB sniffer 抓当时可用的日文官方程序，观察到该程序只支持上传文本、删除文本，不能下载，也没有显示其他文件格式。这个限制是当时那款 Dataplus 2 官方工具的观察，不能直接推广到 `EW-V2800H` 或后来的 `libexword`。

## 激活与包格式

文章记录了两个关键点：

1. 设备链路需要先激活：在 interrupt pipe 上发送 USB control message，request type 为 `0x41`，request value 为 `0x01`。没有这一步，设备不响应后续包。
2. 命令是 packet-oriented，但作者当时还没有识别成 OBEX。

作者当时写下的格式：

- byte 0：sequence number；
- byte 1：packet type；
- command packet type 形如 `0x8X`；
- byte 4–5：后续 16 位参数的数量；
- 参数之后是 16 位宽字符命令字符串，最后以一个值为零的单字节结束；
- ACK/Response 以 `0xA0` 开头；
- NACK 以 `0xD0` 开头；出错后设备可能关闭连接并显示错误。

**原文有一处需要保留的歧义**：命令包长度写在 byte 3，但 ACK/Response 的长度写在 byte 2。这里按原文照录，不把它擅自“修正”为统一布局；若要实现解析器，必须用自己的抓包和 `libexword` 源码交叉验证。

作者列出的命令字符串包括：

```text
_Model
_List
_Cap
_Unlock
_CName
_CryptKey
```

原文的列表中 `_List` 重复出现一次。看到这些名字只能证明作者在流量里辨认出了相应字符串，不代表他已经实现了每个命令。

## 评论区补充

快照共有 12 条评论/引用，主要价值是记录作者进度和其他用户的机器背景，不是完整协议说明：

- **2010-02-28，作者 Thias**：称进展缓慢，已经能取得设备里的文件目录，还看见 UI 中不可见的文件；当时最大的障碍是尚未找到从内部存储读取文件的命令。
- **2010-04-10，Alex**：说自己的机器是中国市场的英汉词典 `EW-V2500L`，猜测可能兼容 Ex-Word，想参与逆向；这是评论者自述，没有后续成功通信记录，不能当成 `EW-V2800H` 的实测证据。
- 其他评论多是在询问能否安装自定义词典、转换旧附加词典、在 Mac 上添加词典或移植 Linux；没有给出可复现的方案。
- **2012-09-11，作者**：回复说最近在这个方向没有太大进展。
- 有一条 Pingback 指向后来的 `27714 Compiling LibExWord on Mac OS X`。
- 全部评论都没有 TEST MENU 步骤或替代组合键。

## 与 5987 的关系

`5877` 是“看见包结构但还没认出 OBEX”；`5987` 则明确写出 USB 上使用的是 OBEX，并给出成功响应 `A0 00 07 11 00 08 00`。后来 `libexword` 实现了 OBEX 路线。

所以研究顺序应是：

1. 用 `5877` 理解作者怎样从 USB 描述符、官方程序和抓包走到协议线索；
2. 以 `5987` 和本地 `libexword/protocol.txt` 作为 OBEX 与文件操作的依据；
3. 不把 `5877` 的 `0x8X` 草案直接当成 `EW-V2800H` 当前可用的命令表。

## 对 `EW-V2800H` 的意义

用户报告以前已经编译过本地这些 repo 的源码，并成功向这台 `EW-V2800H` 传输 TXT。这是比“某台日本 Dataplus 3 可以”更直接的本机证据：至少有一条主机侧编译与文本传输路线在这台机器上真实工作过。

`5877` 能补充的是同系列 USB 设备如何从旧的 Casio 协议演化到 OBEX 的背景，以及“必须激活链路”这类底层线索；它不能单独证明 `EW-V2800H` 的固件代际，也不能解释现在为什么进不去 TEST MENU。本机现已记录 `Model`、USB 描述符，并已重建 `build/exword` 跑通 TXT 上传（见 [transfer-2026-12-31.md](transfer-2026-12-31.md)）；`BIOS Ver` 仍待从 TEST MENU 取得。
