# DP3 / SH3 原生 Hello 实验

## 结论

可以给这台很可能是 Dataplus 3（SH3）的 `EW-V2800H` 编写原生 C 程序，并打包成 EX-word 的 `.d01` add-on。当前已经离线编译出一个显示 `Hello, world!` 的最小实验包：

```text
apps/hello-dp3/build/cn/HDPL3/hello3.d01
```

它不是 TXT，也不是 DP5/6/7 的 `HELLO`：目标架构是 SH3 大端，入口 `0x70000080`，使用旧 DP3 系统提供的文本 syscall。**尚未在唯一一台实机上安装验证。**

## 为什么这次不是猜

依据来自 `dictscript` 的 `copy_nand`：

```text
_GIT_IGNORE__/3rd_repo/dictscript/softwares/run-on-dictionary/copy_nand/src/copy_nand.c
```

它已经在 DP3 上使用系统自身的文本绘制路径：

- `sys_0x07()`：准备/清空文本显示环境；
- `sys_printxy(x, y, text, &font)`：写文本，syscall `0x1b`；
- `sys_0x01(origin, 0, 0x210, 0x140)`：提交显示区域，syscall `0x01`。

`copy_nand` 还会根据 `0x8000ff80` 处是否存在 `CASIODICS` 头切换 `origin`：有头为 `0`，无头为 `-48`。`0x210 × 0x140` 是 528×320；老机器无头时 `origin=-48`，对应实际 480 宽屏。本实验照搬这一逻辑。

## ABI 与工具链

- CPU：SH3，大端，编译参数 `-mb -m3 -mexword -mrenesas`。
- 链接：`-nostdlib`，使用工具链自带的 `exword.ld` 与 `exword_crt0.o`。
- ROM 起点：`0x70000080`；RAM 起点：`0x7400004c`。
- syscall 入口：系统入口指针存于 `0x74000000`；syscall 号放 `r0`，参数放 `r4-r7`，返回值在 `r0`。
- SH ELF 的 C 符号带前导下划线：C 里调用 `sys_printxy`，汇编必须导出 `_sys_printxy`。
- `font_t` 为 6 字节、2 字节对齐：`w1`、`idx`、`size`、`style`。

本实验使用 `copy_nand` 同款字体参数：

```c
font.w1 = 0;
font.idx = 1;
font.size = 0x10;
font.style = 0;   /* 标题行用 0x01 */
```

工具链保存在 `_GIT_IGNORE__/toolchain/devkitPro`。它是旧版 x86_64 MaxSignal devkit，原本依赖缺失的 Homebrew 动态库；已把 `libmpc`、`libmpfr`、`libgmp`、`libiconv` 保存到 `_GIT_IGNORE__/toolchain/libs` 并重定向 `cc1`、`gcc`、`collect2`、`lto-wrapper`、`cpp` 的依赖，因此现在可在本机离线重建。

## 构建与静态验证

```bash
cd apps/hello-dp3
make clean && make
```

已验证：

- `hello3.elf`：ELF32、big endian、Renesas SH、`Flags: 0x3, sh3`，入口 `0x70000080`；
- `hello3.d01`：660 字节，头为 `CASIODICPLUGIN10`，模块名 `hello3`；
- 反汇编中 `_sys_0x07`、`_sys_0x01`、`_sys_printxy` 分别加载 syscall 号 `7`、`1`、`0x1b`；
- 延时循环未被优化掉，常量为 6000 万；
- 字符串 `Hello, world!` 位于 `.rodata`；
- `build/cn/HDPL3` 下三个 HTML 为 CRLF，`fileinfo.cji` 为空；
- 元数据严格参照 `copy_nand` 的 CN DP3 模板：`dicapl="700"`、`addin="ON,hello3.d01"`。

## 运行行为与限制

程序显示三行：

```text
Hello, world!
Native DP3 / SH3 add-on
Returning to menu...
```

随后忙等约几秒，再 `return -2` 按 add-on 约定返回菜单。延时时间取决于 SH3 实际主频，未在实机标定。

目前没有确认可用的 DP3 按键读取 syscall，因此第一版不等待按键。也不建议改成无限循环：虽然屏幕会一直保留，但用户可能只能断电退出。

## 安装前必须知道

- 这是实验性 add-on，不是固件刷写；正常返回码为 `-2`。
- 但仍未在 `EW-V2800H` 上实测，可能存在显示不刷新、文字偏移、延时过短/过长、返回后菜单未重绘等情况。
- 安装前优先确认 `SERVICE MENU` / SD 备份或至少确认可以移除 add-on 恢复。
- 不要运行 `OS UPDATE`、`dict reset`、格式化或写固件区。
- 不要安装 DP5/6/7 SH4A 的 `HELLO`、`gnuboy-ex`、`exword-hardware-dump`、`RRDMP`。
- **安装通道目前被堵死**：`dict install` 只能在 `library` 模式下工作，而本机 `connect library cn` / `connect library ja` 都被固件拒绝（响应 `0x50`，屏幕提示“该译天下软件不适用本机型”），见 [library-mode-rejected-2026-12-31.md](library-mode-rejected-2026-12-31.md)。所以本包只完成了离线构建，没有安装，也不存在已验证的安装命令。
- 如果以后找到可用的 library 通道，安装前还要先修 `dict.c` 的 `_crypt()` 64 位 `long` 越界问题（l69d 的发现），否则 `dict install` 会写出错误数据；并且 `dict install` 会 mkdir / 写入设备，必须先有备份。
- 供参考的假设流程（**当前不适用**，因为 library 连接被拒）：

  ```text
  connect library cn
  dict install HDPL3
  ```

## 下一步

1. 先找有没有别的安装通道（SD 卡、测试菜单、固件层），或者确认本机确实不支持 add-on；
2. 只有找到可用通道并确认备份/恢复手段后，才谈把 `HDPL3` 安装到实机；
3. 若显示正常，再研究 DP3 按键输入、清屏/绘图接口和更完整的 UI；
4. 继续在离线资料里找 DP3 的按键矩阵或输入 syscall，不凭空猜地址。
