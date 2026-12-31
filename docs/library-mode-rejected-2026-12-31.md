# 2026-12-31：library 模式被 EW-V2800H 固件拒绝

## 屏幕提示

用户拍摄的词典屏幕（`我的书库` 界面，`PC链接` 高亮）显示：

```text
该译天下软件不适用本机型
按[输入]键，关闭该窗口

电脑通信中
按[退出]键，退出通信状态
```

“译天下”是卡西欧中国电子辞典（EW-V、E-A、EV-SP 等系列）配套 PC 软件的牌子，例如给“我的书库”传 TXT 的 `译天下 TextLoader`。设备把这次连接识别成“译天下”系列里的某种 PC 软件，然后直接回复“不适用本机型”。

## 抓到的响应码

`build/libexword-src/src/main.c` 的 `connect` 现在会打印响应码（`connect failed (response 0x%02x)`），该改动已并入 `patches/libexword-modern-macos.patch`。

| 命令 | connect 头 version / locale | 响应 | 结果 |
| --- | --- | --- | --- |
| `connect text cn` | `0x60` / `0x60` | `0x20` | 成功（此前已多次实测，能 list / send / delete） |
| `connect library cn` | `0x51` / `0x60` | `0x50` | 失败，屏幕提示“该译天下软件不适用本机型” |
| `connect library ja` | `0x11` / `0x20` | `0x50` | 失败，随后设备从 USB 消失 |

说明：

- `0x50` 是 OBEX 风格错误码（标准 OBEX 里 `0x50` = Internal Server Error）；`libexword` 只把 `0x20` 当成功。
- 两种 library 连接的 version / locale 与 `libexword/protocol.txt` 的规定一致：Library = `<region> - 0x0f`，TextLoader = `<region>`。所以不是参数写错，而是固件不接受。
- 失败一次后设备会重新枚举 USB；再失败一次后离开 USB。要再试需要按 `[退出]` 回到词典界面，再重新进入 `PC链接`。
- 调试输出（`set debug 4`）显示：`connect library cn` 的响应只有 3 字节，`hdr->rsp = 0x50`。

## 这意味着什么

`libexword` 的 `dict` 系列命令（`dict install` / `dict list` / `dict auth` / `dict reset` …）只有在 library 模式下才能用：`text` 模式下执行 `dict list` 会提示 `Only available in library mode.`。EW-V2800H 的固件拒绝 library 连接，所以：

- 不能通过 `libexword dict install` 把 `.d01` add-on 安装到这台机器；
- 离线编译出的 `apps/hello-dp3/build/cn/HDPL3/hello3.d01` 仍然只是离线产物，**没有安装，也没有可用的安装通道**；
- 目前唯一验证可用的主机通道是 `text cn`（译天下 TextLoader）：可以 `list` / `send` / `delete` `\_INTERNAL_00` 里的 TXT。

这不是 DP3 代际的普遍情况：日本 `XD-SW6400`（DP3）能连 `library ja`（见 l69d/casio-dataplus-jailbreak），中国 `EV-SP2900`（DP4）也能 `connect library cn`（见 `5987` 评论）。所以这是 `EW-V2800H` / `L338` 固件自己的限制——它很可能只带 TextLoader，不带追加词典（Library）功能。

## 本次没有做的事

- 没有执行 `dict install`、`dict reset`、`dict auth`、`format`、`delete`、`OS UPDATE` 或任何固件写入；
- 没有改动设备上的任何文件（这次连连接都没建立）。

## 后续可选方向（均未执行）

1. 重进 `PC链接` 后用 `connect text cn` 做一次对照，确认 text 模式不受影响；
2. 试 `connect cd cn`（CDLoader，version `0xf0`、locale `0x60`），预计同样被拒，仅作确认；
3. 从测试菜单（`VERSION` 画面之外）看是否有追加词典 / add-on 相关入口，只读记录，不选会写盘的项目；
4. 研究 text 模式下能否 `set mkdir on` + `setpath` 建目录并直接塞入 `_CONTENT` 结构——但固件既不认 library 软件，大概率也没有 add-in 启动器，优先级低；
5. 真要在这台机器上跑代码，只剩固件层路线（测试菜单 `DATA OUT` 备份、`OS UPDATE` 格式研究等），风险高，且需要先有可恢复的固件备份。
