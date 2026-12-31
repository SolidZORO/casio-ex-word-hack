# 2026-12-31：`USB CHECK` / `USB SPEED TEST` 实测记录

## 菜单路径

用户用老机型组合 `Left + Back + Delete + Power` 进入测试模式后，逐级拍到的菜单：

```text
MANUAL MENU
  7. USB CHECK
       USB MENU
         1. Factory Test
         2. LoopBack Test
         3. Speed Test
         4. Change DD Reset Time (Now= NONE)
         5. USB Loopback packet Test
         6. Projector Link Test
```

对应照片：

- [MANUAL MENU](../docs/assets/ew-v2800h-manual-menu.jpg)
- [SUB DISPLAY MENU](../docs/assets/ew-v2800h-sub-display-menu.jpg)
- [USB MENU](../docs/assets/ew-v2800h-usb-menu.jpg)

`MANUAL MENU` 的完整 12 项为：

```text
1.  DISPLAY CHECK
2.  MEMORY CHECK
3.  FLASH CHECK
4.  INPUT CHECK
5.  SD-Card CHECK
6.  AUDIO CHECK
7.  USB CHECK
8.  OTHERS CHECK
9.  BACK LIGHT CHECK
10. FLASH UTILITIES
11. SERVICE MENU
12. FULL RESET (CONFIG & DICS)
```

菜单语言是英文，不是系统界面的简体中文。`SUB DISPLAY MENU`（`1. DISPLAY CHECK` 下）有 `MENU-1` 到 `MENU-5` 五项；`MENU-5` 被选中时副屏显示 `手書きパネル コントラスト設定`，说明这一页至少部分复用了日版机型的显示测试。

## 当前进入的是 `Speed Test`（第 3 项）

用户进入 `USB MENU → 3. Speed Test` 后，设备通过 USB 重新枚举，macOS 侧仍是：

| 字段 | 实测值 |
| --- | --- |
| Vendor / Product | `CASIO` / `CESG502` |
| VID:PID | `07cf:6101` |
| USB 版本 | `bcdUSB 0x0200`（USB 2.0 描述符） |
| 实际链路 | Full Speed，12 Mb/s（`USBSpeed = 1`，`UsbLinkSpeed = 12000000`） |
| 设备类 | `bDeviceClass = 0`（由接口定义） |
| 配置 | 1 个配置、1 个接口、3 个端点 |
| 接口 | `bInterfaceClass = 0xff`、`SubClass = 0x00`、`Protocol = 0xff`（厂商自定义） |
| Bulk OUT | `0x01`，`bmAttributes = 0x02`，`wMaxPacketSize = 64` |
| Bulk IN | `0x82`，`bmAttributes = 0x02`，`wMaxPacketSize = 64` |
| Interrupt IN | `0x83`，`bmAttributes = 0x03`，`wMaxPacketSize = 8`，`bInterval = 2` |
| 最大功耗 | `bMaxPower = 50`（100 mA） |

这组三端点布局和普通 Ex-word PC-link 相同，所以仅凭描述符无法区分模式；区别在于设备端是否回应 OBEX。

## 探测结果

在 `Speed Test` 状态下做了以下只读 / 最小测试：

1. 用 `build/exword` 发送 OBEX `connect text cn`（11 字节，写入 Bulk OUT `0x01`）：
   - `obex_bulk_write()` 成功发出；
   - 等待 6 秒和 20 秒都没有收到响应；
   - 不像 `text cn` 或 `library` 模式那样返回 `done` / `0x50`。
2. 直接读 Bulk IN `0x82`（短超时）：
   - 没有有效数据；
   - 偶发 `LIBUSB_SUCCESS` 且 `transferred = 0` 的 0 字节完成，大约每 500 ms 一次，其余请求超时；
   - 没有可解析的 OBEX 响应头。
3. 读 Interrupt IN `0x83`：
   - 没有有效负载，只有 0 字节完成或超时。
4. 向 Bulk OUT `0x01` 写入 64 字节递增测试图案 `0x40..0x7f`：
   - 写入成功（64 字节全部被接收）；
   - 随后连续读 Bulk IN `0x82` 约 2 秒，没有回显、没有相同图案、没有长度非零的数据；
   - 设备没有掉线，之后仍能读到完整描述符。

## 结论

- `USB SPEED TEST`（`USB MENU → 3. Speed Test`）是工厂 / 维修用的 USB 测试模式，不是 PC-link、TextLoader 或 Library 模式。
- 它**不回应 OBEX `connect`**，因此不能在这个状态下用 `libexword` 传 TXT，也不能用 `dict install` 装 `.d01`。
- 设备在这个模式下只枚举出标准的三端点厂商接口；Bulk OUT 可接收数据，Bulk IN 没有回显或协议响应。它可能是在等 Casio 工厂测试治具 / PC 端专用工具发特定测试命令，也可能是设备端独立测速，目前没有公开资料说明其协议。
- 这不构成安装自制程序的通道；对自制软件研究而言，`USB MENU` 目前的价值只是确认 USB 物理链路、枚举和端点工作正常。

## `USB MENU` 其余项目（尚未实测）

| 项目 | 推测 / 已知 | 建议 |
| --- | --- | --- |
| `1. Factory Test` | 工厂测试入口，协议未知 | 未确认行为前不把它当成安装器；可只读观察屏幕提示 |
| `2. LoopBack Test` | 回环测试，可能配合测试治具或 PC 端工具 | 先记录屏幕提示；不要长时间灌数据 |
| `3. Speed Test` | 已实测：重新枚举为 `07cf:6101`，不回应 OBEX | 本次记录 |
| `4. Change DD Reset Time (Now= NONE)` | 修改 DD 复位时间，具体含义未知 | 不要改值，避免留下配置变化 |
| `5. USB Loopback packet Test` | 包级 USB 回环测试 | 未确认协议前不尝试 |
| `6. Projector Link Test` | 投影仪联动测试，疑似给带投影功能的机型 / 底座用 | 本机没有投影功能，预计不适用 |

## 对研究路线的意义

真正更值得优先看的仍是 `MANUAL MENU` 里的 `10. FLASH UTILITIES`（照片见 [ew-v2800h-flash-utilities.jpg](assets/ew-v2800h-flash-utilities.jpg)）和 `11. SERVICE MENU`。

本机 `FLASH UTILITIES` 实测菜单（2026-12-31 照片）：

```text
1. DATA OUT
2. DATA IN
3. USERAREA COPY(DRV0 -> SD)
4. USERAREA COPY(SD -> DRV0)
5. TJFS PHYSICAL FORMAT
6. FORCE STRONG FORMAT
```

按 `l69d/casio-dataplus-jailbreak` 对同代 XD-SW6400 的记录：

- `USERAREA COPY(DRV0 -> SD)`：只读用户区并写到 SD，适合先验证 SD 卡 / 备份流程。
- `DATA OUT`：Flash 导出到 SD，是取得固件镜像的 dump 路线；如果真能导出，就为后续恢复提供了基础。
- `DATA IN`、`USERAREA COPY(SD -> DRV0)`：会写回设备，没备份前绝不选择。
- `TJFS PHYSICAL FORMAT`、`FORCE STRONG FORMAT`：格式化，绝不选择。
- `11. SERVICE MENU`：可能包含备份、恢复、删除密码等；先记录是否要求密码。
- `5. SD-Card CHECK`：确认 SD 卡读写是否正常，为 `DATA OUT` 备份做准备。

SD 卡注意：`l69d` 的 XD-SW6400 使用全尺寸 SD、约 1 GB 上限、不支持 SDHC，且需要 FAT 格式。`EW-V2800H` 的 ZOL 参数只写“SD 卡”，未写最大容量；本机很可能同代，建议先用一张老的 ≤1 GB 全尺寸 SD（FAT16）卡，并用 `5. SD-Card CHECK` 确认能识别后再尝试 `USERAREA COPY(DRV0 -> SD)` / `DATA OUT`。

### 2026-12-31 实测：8 GB TF 卡 + SD 卡套无法格式化

用户把一张 8 GB TF 卡装入 SD 卡套插入 `EW-V2800H`，设备提示需要格式化，但多次尝试都格式化失败。卡插在 Mac 读卡器上检查正常：

| 字段 | 实测值 |
| --- | --- |
| 卷名 | `8GV1` |
| 容量 | 8.0 GB（7951351808 字节） |
| 分区表 | MBR（`FDisk_partition_scheme`） |
| 文件系统 | FAT32（`DOS_FAT_32`） |
| 介质 | Secure Digital，可读写，Mac 上可正常挂载 |

判断：

- 8 GB 的 SD 卡按规范属于 **SDHC**（SD 2.0，容量 >2 GB）。2007 年的 DP3 机型（同代 XD-SW6400 已确认约 1 GB 上限、不支持 SDHC）通常只支持标准 SD（SD 1.x，≤2 GB，很多机型实际只保证 ≤1 GB）。
- 设备“提示格式化但总是失败”很符合这种情况：卡检测到了，但底层 SD 控制器 / 格式化程序无法正确操作 SDHC 卡；在电脑上格式化成 FAT32 也不能解决控制器层面的 SDHC 不兼容。
- TF 卡 + SD 卡套本身也可能增加兼容性问题；老设备更推荐直接用全尺寸标准 SD 卡。

建议：

1. 换一张 **全尺寸标准 SD 卡（非 SDHC/SDXC），512 MB / 1 GB / 2 GB，FAT16**；1 GB 最稳妥。
2. 插入后先走 `MANUAL MENU → 5. SD-Card CHECK`，确认能识别并通过检查。
3. 如果还想验证这张 8 GB 卡：可在 Mac 上把它重新分区成 **1 GB 的 FAT16（MBR）分区**再试；但即使分区变小，SDHC 协议不兼容仍可能失败，所以不要把它当作可靠方案。

2026-12-31 已按方案 3 在 Mac 上实测重分区（用户授权，清空原 `8GV1` 数据）：

```text
/dev/disk8  MBR  FDisk_partition_scheme  8.0 GB
  disk8s1   DOS_FAT_16  CASIO1G  1.0 GB
  (free space)                  7.0 GB
```

- 分区后卷名为 `CASIO1G`，文件系统 `MS-DOS FAT16`，可用空间约 997.7 MB，已从 Mac 安全弹出。
- 实测结果：把 1 GB FAT16 分区插回 `EW-V2800H` 后，设备仍提示“格式化不正确”。即使容量缩小到 1 GB、文件系统为 FAT16，仍无法使用；结合 8 GB TF 属于 SDHC，基本可以确认是 **SDHC 协议 / 控制器不兼容**，不是文件系统问题。这张卡可以放弃用于本机，后续需要真正的标准 SD 卡（非 SDHC/SDXC，≤2 GB，最好 1 GB）。

建议的安全顺序：

1. `5. SD-Card CHECK` 确认卡可用；
2. `3. USERAREA COPY(DRV0 -> SD)` 验证整条 SD 备份链路；
3. 把卡插到电脑上检查生成的文件（大小、头、哈希）；
4. 再考虑 `1. DATA OUT` 做固件 dump。

明确不要碰：

- `12. FULL RESET (CONFIG & DICS)`（会清配置和词典数据）；
- `FLASH UTILITIES → DATA IN`、`USERAREA COPY(SD -> DRV0)`、`TJFS PHYSICAL FORMAT`、`FORCE STRONG FORMAT`；
- 任何 `OS UPDATE` / 固件写入；
- `Change DD Reset Time` 的数值修改。

## 安全说明

- 本次只发送了 11 字节 OBEX connect 和 64 字节递增图案到厂商自定义 Bulk OUT；没有发送固件、擦除、格式化或 `DATA IN` 类命令。
- 64 字节回环测试后设备仍保持 `07cf:6101` 枚举；随后又做了一次 6 秒 OBEX connect 探测并在超时后中止进程，之后 macOS 上已看不到 `CESG502`。可能是测速模式超时退出、设备因收到未识别 OBEX 包退出，或主机中止传输导致掉线；不影响设备本体，重新进入所需模式即可。
- 若设备当前已退出该模式，重新用 `Left + Back + Delete + Power` 进入 `TEST MENU`，再走到 `MANUAL MENU → 7. USB CHECK → USB MENU` 即可。
