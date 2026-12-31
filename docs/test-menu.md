# 进入 Casio 隐藏 TEST MENU

## 2026-12-31 实机确认：EW-V2800H 用的是老机型组合

用户报告：`5987` 评论里的 `Back + Page-up + Power` 三键只会弹出 Model 小窗，之后按 `Right, Right, Enter` **进不去** TEST MENU；改用 l69d/casio-dataplus-jailbreak README 里记录的**老机型组合**后成功进入测试模式：

```text
关机 → 按住 Left + Back + Delete + Power（约 5 秒）→ 出现弹窗后松开
→ Right, Right, Enter（或 決定）
```

这修正了之前只按 `5987` 评论操作的做法：对 `EW-V2800H`（`L338` / DP3）有效的是 `Left + Back + Delete + Power` 这一套。`5987` 评论那套对较新的机型有效。

## 2026-12-31 实机菜单结构（照片归档）

三键启动时覆盖在词典目录界面上的弹窗（照片 [ew-v2800h-boot-popup.jpg](assets/ew-v2800h-boot-popup.jpg)）：

```text
MODEL : L338
OS  Ver. 01.00  2007/12/19 14:44
APL Ver. 01.00  2007/12/20 21:20
```

弹窗没有单独的 `BIOS Ver` 字段；`MODEL` 与 `VERSION` 画面的 `MODEL NO.: L338` 一致。

进入后实际看到的 `MANUAL MENU` 是英文菜单，共 12 项，照片见 [ew-v2800h-manual-menu.jpg](assets/ew-v2800h-manual-menu.jpg)：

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

已拍到的子菜单：

- `1. DISPLAY CHECK` → `SUB DISPLAY MENU`：`1. MENU-1` … `5. MENU-5`（照片 [ew-v2800h-sub-display-menu.jpg](assets/ew-v2800h-sub-display-menu.jpg)）。
- `7. USB CHECK` → `USB MENU`（照片 [ew-v2800h-usb-menu.jpg](assets/ew-v2800h-usb-menu.jpg)）：

```text
1. Factory Test
2. LoopBack Test
3. Speed Test
4. Change DD Reset Time (Now= NONE)
5. USB Loopback packet Test
6. Projector Link Test
```

`USB MENU → 3. Speed Test` 已实测：设备会重新枚举为 `07cf:6101`（三端点厂商接口），不回应 OBEX `connect`，Bulk IN 无回显，因此不是 TXT 传输或 `.d01` 安装通道。完整探测数据与其余 USB 项说明见 [usb-check-speed-test-2026-12-31.md](usb-check-speed-test-2026-12-31.md)。

- `10. FLASH UTILITIES`（照片 [ew-v2800h-flash-utilities.jpg](assets/ew-v2800h-flash-utilities.jpg)）：

```text
1. DATA OUT
2. DATA IN
3. USERAREA COPY(DRV0 -> SD)
4. USERAREA COPY(SD -> DRV0)
5. TJFS PHYSICAL FORMAT
6. FORCE STRONG FORMAT
```

风险分级（依据 `l69d/casio-dataplus-jailbreak` 对同代 XD-SW6400 的记录与本机菜单）：

| 项目 | 作用 | 风险 / 建议 |
| --- | --- | --- |
| `1. DATA OUT` | 把 Flash 内容导出到 SD | 只读设备，写入 SD；**固件 dump 路线**，但需要可用的 SD 卡 |
| `2. DATA IN` | 把数据写回 Flash | ☠️ 变砖按钮；没有校验过的镜像绝不选择 |
| `3. USERAREA COPY(DRV0 -> SD)` | 把用户区复制到 SD | 只读设备；建议先做它验证 SD 卡和流程 |
| `4. USERAREA COPY(SD -> DRV0)` | 用 SD 覆盖用户区 | 会覆盖用户区，不要在还没有备份时选择 |
| `5. TJFS PHYSICAL FORMAT` | 物理格式化 TJFS 文件系统 | ☠️ 不要选 |
| `6. FORCE STRONG FORMAT` | 强制格式化 | ☠️ 不要选 |

仍待记录：`SERVICE MENU` 是否要求密码、`DATA OUT` / `USERAREA COPY` 对 SD 卡容量和格式的要求、执行后的实际输出文件。进入后先只读记录，不要选 `OS UPDATE`、`RESET`、`FULL RESET`、格式化、`DATA IN`、`SD -> DRV0` 或修改 `Change DD Reset Time` 之类会写盘 / 改配置的条目。

## 来源与可信度

这个方法来自 Thias 博客文章评论区：

- 发布者：`indaejeon`
- 日期：2011-07-14
- 原评论位置：文章评论第 17 条附近
- 后续确认：博客作者 Thias 在 2011-07-15 回复“I confirm the trick to get to the test Menu works on my casio dictionary.”

这是社区验证的方法，不是 Casio 官方维修手册。原作者没有说明测试机器的具体型号，也没有证据表明所有 Dataplus 3 子型号的按键布局完全一致。

## 原评论

> Power off dictionary  
> Hold the go-back key (for newer modules it is near the four navigation keys older modules it is on the left), the page up key and the power key for maybe 5 seconds until it beeps and the screen light on and popup a window shows the Model and the BIOS Ver  
> Release the three keys and press the right navigation key two times then press enter key then it will beep two times and enter the hidden TEST MENU

## 中文步骤

1. 将词典完全关机。
2. 同时按住三个键：
   - 返回键（Go-back；较新型号在四向导航键附近，较老型号在左侧）
   - Page Up 键
   - 电源键
3. 持续按住约 5 秒，直到机器鸣叫、屏幕亮起并弹出一个小窗口，显示 `Model` 和 `BIOS Ver`。
4. 松开三个键。先不要继续按键，记录窗口中的完整文字。
5. 按两次右键。
6. 按回车键。机器应鸣叫两次并进入隐藏的 `TEST MENU`。

## 本机已有证据：VERSION 诊断画面

用户提供了此前进入诊断界面时拍摄的照片：`docs/assets/ew-v2800h-version-screen.png`。屏幕标题是 `*****<< VERSION >>*****`，完整内容见 [device-identity.md](device-identity.md#诊断-version-画面照片)。

关键信息：

| 字段 | 画面上的值 |
| --- | --- |
| MODEL NO. | `L338` |
| FUNC-KEY | `NONE` |
| SND | `USE` |
| OS | `Ver 01.00`，`2007/12/19 14:44` |
| APL | `Ver 01.00`，`2007/12/20 21:20` |
| DATA1 | `Ver 01.00`，`2007/12/20 21:23` |
| DATA2 / DATA3 | `--.--`（空） |

这张照片证明用户此前确实进入过诊断界面，但也带来两点修正：

1. 这个画面不是 `5987` 评论里描述的“显示 Model 和 BIOS Ver 的弹窗”，而是一个 `VERSION` 信息页；它没有显示 `BIOS Ver`。
2. 画面上的 `MODEL NO.: L338` 是固件内部编号，和 `libexword` 读到的 `gy131,ON,0100` / `gy328` 不同；它可能是查找固件、ROM 备份更有用的关键词。

目前还不知道当时是按了什么组合键进入的，也不知道从这一页按方向键/回车能去哪些页面。复现时请先记录按键和后续画面，不要选择任何更新、格式化、恢复或删除类条目。

## 以前进得去，现在进不去：先核对什么

用户此前确实进入过诊断界面（有 `VERSION` 画面照片为证），这是值得认真对待的本机经历，不应先假设是记错。现在进不去，可能是启动状态、实体键辨认或按键时序的问题；现有两篇博客都没有说诊断菜单会随使用次数、时间或固件更新自动消失，也没有给出“第二套备用组合键”。目前能确认的只有 `5987` 评论里的这一套方法，因此先排查启动状态、实体键辨认和按键时序。

### 三键分别是什么

- **Go-back**：评论者的英文叫法。Thias 的英文说明页把日文键盘上的 `戻る (Modoru)` 标为 Back；你的 `EW-V2800H` 是中国版，应找机身上实际印着返回/撤销含义的键，不要把退格键或左方向键当然地当成它。
- **Page Up**：评论者写的是 Page Up。先找实体翻页键里向上翻页的那个，不是字母 `P`，也不是四向导航键的右键。
- **电源键**：用于触发启动时的诊断弹窗。
- 后面的“右键”才是指四向导航键里的右键；“回车键”是确认键。

`EW-V2800H` 的准确键帽丝印和位置没有出现在已归档的网页里。最可靠的办法是拍一张清楚的键盘照片，对照说明书或逐一确认实体键含义，不靠猜。

### 建议的干净重试

1. 先拔掉 USB 线。原文没有把 USB 列为条件，但排除 USB 状态干扰，能更容易看清是否出现首个诊断提示。
2. 确认电量充足；原文没有规定必须换新电池，但低电或启动不稳定不值得用来判断组合键是否有效。
3. 完全关机，等屏幕彻底熄灭。若只是自动熄屏或休眠，先真正关机。
4. 找到并同时按住返回键、Page Up 键、电源键三枚不同的实体键，三枚都保持按住。
5. 原文说约 5 秒后会鸣叫、亮屏并弹出显示 `Model` 和 `BIOS Ver` 的窗口。不要一两秒没反应就松手；若持续 10 秒仍完全无反应，松开，停一会儿再核对键位。
6. 一看到 `Model` / `BIOS Ver` 弹窗，先拍下屏幕，再把三枚键全部松开。
7. 稍停一下，按一次右键、再按一次右键，最后按回车。原文预期是鸣叫两次并进入 `TEST MENU`。
8. 如果这次仍失败，不要连续乱按或尝试随机组合；记录下面的现象即可。

### 用现象缩小范围

| 现在的现象 | 说明 | 下一步 |
| --- | --- | --- |
| 完全没鸣叫、没亮屏，直接普通开机 | 三键组合没有被当成诊断启动，可能是未完全关机、实体键找错或按住方式不对 | 拍键盘照片，核对返回键和 Page Up，再从完全关机试 |
| 有鸣叫或亮屏，但没出现 Model / BIOS 小窗 | 可能过早松键，或其中一个键不是原文所指的实体键 | 用短视频记录手指和屏幕，确认是否曾出现一瞬弹窗 |
| 已出现 Model / BIOS 弹窗，但右键/回车没进菜单 | 三键启动这一步已经成功 | 记下 Model / BIOS，核对四向键和确认键的丝印与按法 |
| 进入 TEST MENU，但看不懂或无法移动 | 组合键有效 | 拍下菜单首页，先不要选任何会写入的条目 |
| 以前能进，现在连首个弹窗都没有 | 现有资料无法证明是固件变化；先按输入条件排查 | 保留“以前成功过”的记录，补充当前照片/视频和电池、USB 状态 |

**TEST MENU 不是传 TXT 的前置步骤。** 用户以前已经通过编译的社区工具传过 TXT，说明文件传输走的是 USB / 软件路线。现在进不去测试菜单，不妨碍先找回以前成功过的可执行文件或构建环境；测试菜单主要帮助确认 `Model`、`BIOS Ver` 和服务信息。

`5877 Hacking the Ex-Word Dataplus 2` 没有补充任何 TEST MENU 方法。它研究的是更老的 Dataplus 2 协议，正文和评论都没有提到这个菜单，不能从它推导出另一套组合键。

## 第一次进去只做这些

- 记录 `VERSION` 画面的 `MODEL NO.`、`FUNC-KEY`、`SND`、`OS` / `APL` / `DATA1` 版本和构建时间。
- 记录 `Model` 的完整字符串。
- 记录 `BIOS Ver` 的完整字符串。
- 记录屏幕语言、菜单标题和按键布局。
- 用手机拍下屏幕，但不要把带个人资料或设备密钥的页面公开。
- 退出前不要保存任何设置。

建议把结果填到 [device-identity.md](device-identity.md) 的“本机记录”表里。

## 测试菜单不是自制软件入口

评论区里能确认的用途是：

- 查看型号和 BIOS 版本；
- 进入 `MANUAL CHECK`；
- 部分机器可进入 `SERVICE MENU`；
- 备份内部存储；
- 执行系统更新或恢复。

没有公开证据表明可以从这里安装任意自制应用。不要把测试菜单和固件加载器混为一谈。

## SERVICE MENU 的已知信息

以下内容来自 2011-07-30 和 2011-08-03 的评论，针对的是当时社区手里的几台 Dataplus 4 / Dataplus 5 机器，不能直接当作 EW-V2800H 的操作说明。

- 部分老机器进入 `MANUAL CHECK > SERVICE MENU` 不需要密码。
- 较新的 E-A300、E-B300 等机型 reportedly 需要密码；评论区没有给出密码，也没有可靠破解方法。
- 备份路径被描述为 `TEST MENU > MANUAL CHECK > SERVICE MENU > BACKUP`。
- 备份文件开头有一个 512 字节的型号信息头，后面接近 DOS FAT16 文件系统。
- 另一个功能是 `FLASH UTILITIES > USERAREA COPY (DRV0 -> SD)`，按文件复制用户区。
- `DELETE PASSWORD` 只对支持欢迎语/告别语用户名和四位密码的机型有意义。

### 建议的谨慎顺序

1. 只进入 `TEST MENU`，记录 Model / BIOS。
2. 如果 `SERVICE MENU` 直接要求密码，停止并记录，不要尝试猜测或绕过。
3. 如果可以看到 `BACKUP`，先确认目标 SD 卡为空卡或已备份卡。
4. 备份完成后先校验文件大小和哈希，再复制到电脑。
5. 在离线副本上分析 512 字节头和 FAT16 结构，不要直接在原卡上修改。

## 不要做的事

- 不要在 `OS UPDATE` 中刷入 XD-SW4800、XD-SW9400 或其他型号的固件。
- 不要用来源不明的 `UPD*.BIN` 或 ROM 备份做恢复测试。
- 不要为了研究密码而反复试错；目前没有公开可靠的密码算法。
- 不要在没备份时执行格式化、恢复、删除密码、`FIRST FORMAT` 或恢复出厂设置一类操作；这些不是解决组合键失灵的已证实办法。
- 如果按键组合没有反应，先核对机身上的返回键和 Page Up 键位置，不要连续尝试随机组合。

## 进入后需要补充的信息

如果本机可以进入，请把以下原始字符串加入研究记录：

```text
Commercial model on label:
Diagnostic VERSION MODEL NO.: L338
Diagnostic VERSION FUNC-KEY / SND: NONE / USE
Diagnostic VERSION OS: 01.00 2007/12/19 14:44
Diagnostic VERSION APL: 01.00 2007/12/20 21:20
Diagnostic VERSION DATA1: 01.00 2007/12/20 21:23
TEST MENU Model:
BIOS Ver:
Menu language:
Can enter MANUAL CHECK: yes/no
SERVICE MENU asks for password: yes/no/not checked
Visible service items:
```

如果现在进不去，补充下面这些比只说“没反应”更有助于判断：

```text
机身完整型号：EW-V2800H（已确认）
以前进入诊断界面的证据：VERSION 画面照片（MODEL NO. L338，OS/APL/DATA1 均 01.00，2007-12）
当时进入所用的按键组合：待回忆/确认
以前进入的大致时间：
现在按住三键后：完全无反应 / 有鸣叫 / 亮屏 / 出现 Model 与 BIOS 弹窗 / 进入 TEST MENU
当时是否插着 USB：
电池状态：
键盘照片：待补
屏幕照片或短视频：已有历史 VERSION 画面照片；当前重试的现象仍待补
```
