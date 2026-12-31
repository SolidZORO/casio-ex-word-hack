# Hello DP3：EW-V2800H 原生 add-on 实验

这是一个真正的原生程序，不是 TXT：它编译成 CASIO EX-word 的 `.d01` add-on，在词典自己的 480×320 单色屏上调用系统文本绘制接口显示 `Hello, world!`。

> 当前只完成离线编译和静态检查，**还没有安装到 `EW-V2800H` 实机**。这台机器只有一台，安装前请先确认备份和恢复手段。

## 产物

```text
apps/hello-dp3/
  src/main.c
  src/syscalls.S
  Makefile
  html/cn/
    diction.htm.in
    infdpcn1.htm.in
    infgtcn1.htm.in
  build/cn/HDPL3/
    hello3.d01
    diction.htm
    infdpcn1.htm
    infgtcn1.htm
    fileinfo.cji
```

`hello3.d01` 是 660 字节的 SH3 大端可执行 add-on，模块名 `hello3`，APPID 为 `HDPL3`（`libexword` 要求 5 位）。

## 构建

修好的 SH3 工具链保存在 `_GIT_IGNORE__/toolchain/devkitPro`，不依赖 `/tmp`：

```bash
cd apps/hello-dp3
make
```

如需覆盖工具链位置：

```bash
make DEVKITPRO=/path/to/devkitPro
```

## 程序做了什么

1. 读取 `0x8000ff80` 处是否带 `CASIODICS` 固件头，决定显示横向原点 `0` 或 `-48`（与 `dictscript` 的 `copy_nand` 一致）。
2. 调用 syscall `0x07` 准备文本显示环境。
3. 调用 syscall `0x1b`（`sys_printxy`）显示三行文字。
4. 调用 syscall `0x01` 刷新 `0x210 × 0x140` 显示区域。
5. 忙等约几秒后 `return -2`，按 EX-word add-on 约定返回菜单。

延时循环是 `volatile` 计数，默认 6000 万次，实际秒数取决于 SH3 主频，只能算“几秒级”。可以用 `HELLO_WAIT_ITERATIONS` 覆盖：

```bash
make clean && make HELLO_WAIT_ITERATIONS=120000000UL
```

目前公开的 DP3 资料里没有确认可用的按键读取 syscall，所以这一版不等待按键，也不无限循环占用设备。

## 安装（未执行）

`libexword` 的 `dict install <APPID>` 会在当前目录寻找同名目录，并且**只能在 `library` 模式下工作**。本机 `connect library cn` / `connect library ja` 都被固件拒绝（响应 `0x50`，屏幕提示“该译天下软件不适用本机型”），所以下面的安装流程目前**不适用于 `EW-V2800H`**，仅作为未来找到 library 通道后的参考：

```bash
cd apps/hello-dp3/build/cn
../../../../build/exword
```

进入交互命令行后（当前会失败）：

```text
connect library cn
dict install HDPL3
```

移除：

```text
dict remove HDPL3
```

安装前请先读 [../../docs/native-hello-dp3.md](../../docs/native-hello-dp3.md) 和 [../../docs/research-roadmap.md](../../docs/research-roadmap.md)。不要安装任何面向 DP5/6/7 SH4A 的 `.d01`。
