# Dell OptiPlex 7080 SFF 黑苹果 EFI

**macOS Tahoe 26.7.5 (25G450) · OpenCore 1.0.8 RELEASE · 04 版**

这套配置在一台 i5-10600K、RX 560 和 Intel AC 8265 的 7080 SFF 上从 macOS Sequoia 15.6 原地升级至 Tahoe。默认 [EFI](EFI) 保留升级后日常使用的 04 版。系统 Wi-Fi 菜单和蓝牙已启用，**AirDrop 实测双方都无法发现对方**。

> [!IMPORTANT]
> 全部配置都是脱敏模板。使用前在仓库外的工作副本中填写自己的 SMBIOS 四项信息。不要直接替换内置 EFI。先备份原引导和数据，准备能独立启动的 U 盘。此配置使用 RX 560 输出画面，单核显机器不能直接套用。

## 实机状态

| 项目 | 配置与结果 |
| --- | --- |
| 主机与 CPU | Dell OptiPlex 7080 SFF，i5-10600K，6 核 12 线程。XCPM、X86PlatformPlugin 已加载 |
| 机型 | iMac20,2，保留原系统身份升级 |
| 图形 | Radeon RX 560 4 GB，DP 主显示器，Metal 2。UHD 630 使用无显示输出的 0x9BC80003，IntelAccelerator 已加载 |
| 有线网络 | IntelMausi 1.0.8，正常 |
| 无线网络 | AC 8265，8086:24FD。ForbiddenItlwm 0.8.0-alpha.2，系统 Wi-Fi 菜单可用。绑定无线接口访问路由器，5 次均有回复 |
| 蓝牙与隔空投送 | Intel 8087:0A2B。04 版加载 BTLEAdvFixup 0.9.15，AWDL 收发模式已启动。测试时信道 161，未发现对端，未验证传输 |
| 音频 | RX 560 的 DP 音频可用。未识别主板模拟音频输入输出 |
| USB | UTBMap 保留 26 个逻辑端口，XhciPortLimit 开启。HS14 为内部蓝牙。尚未逐口精简，其他机器请重新测量 |
| 睡眠 | 未完成睡眠、唤醒和深度休眠验证 |
| 系统保护 | SIP、authenticated root 开启，当前系统快照已密封。OpenCore 的 SecureBootModel 为 Disabled |
| 启动时间 | 系统盘多次启动 TRIM 约 19–27 秒。保留 SetApfsTrimTimeout=-1 和 5 秒菜单，未实施检查报告中的优化建议 |

## 选择配置

所有模板共用根目录的 EFI 文件。每次只选择一份，把它复制到**测试盘**的 `EFI/OC/config.plist`，并在所选副本内填写身份信息。

| 文件 | 用途 |
| --- | --- |
| [EFI/OC/config.plist](EFI/OC/config.plist) | 当前 04 版，系统 Wi-Fi 菜单和实验性 AWDL 参数，保留实测状态 |
| [02-Upgrade-Wired.plist](Profiles/02-Upgrade-Wired.plist) | 原地升级及有线回退，禁用两套 Wi-Fi 驱动，保留原蓝牙驱动 |
| [03-WiFi-HeliPort.plist](Profiles/03-WiFi-HeliPort.plist) | 备选 itlwm 路线，需另装 [HeliPort](https://github.com/OpenIntelWireless/HeliPort/releases/tag/v1.5.0)。未在这次 Tahoe 环境做完整验证 |
| [04-WiFi-only.plist](Profiles/04-WiFi-only.plist) | 系统 Wi-Fi 菜单，保留原蓝牙，关闭实验性蓝牙补丁 |
| [04-BT4-experimental.plist](Profiles/04-BT4-experimental.plist) | 额外的蓝牙 4.x 测试参数，未实测，可能影响蓝牙扫描。日常不推荐 |

## 首次使用

1. 先确认硬件相符。保留可引导的原 EFI 和单独的数据备份，使用文件保险箱时确认恢复方式可用。测试时将显示器接 RX 560。
2. 复制完整的 `EFI` 到 FAT32 测试盘根目录。根据上表选择配置，在 `PlatformInfo → Generic` 填入本机的 `SystemSerialNumber`、`MLB`、`SystemUUID` 和 6 字节 Data 类型的 `ROM`。模板前三项为空，ROM 为 6 个零字节。原机升级可保留自己原有且匹配的机型信息，新装可参考 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)。不要提交填写后的配置。
3. 用 [OpenCore 1.0.8](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) 中的 ocvalidate 校验测试盘配置。Dell 开机按 F12 选择 UEFI 测试盘，确认能启动现有系统、键鼠及显示输出正常。
4. 当前配置保留原机 ACPI 和 USB 映射。实机插口布局可能与 7080 MT、MFF 和其他 SFF 不同。未完成端口映射前，直接关闭 XhciPortLimit 可能导致部分插口失效。

[升级与回退记录](Docs/Upgrade.md) · [04 版 EFI 实机检查报告](Docs/EFI-Audit.md) · [驱动版本、来源和许可](Docs/Components.md)

## 本机检查工具

在 macOS 下使用 Python 3。脚本只读取状态，执行前可以先查看源码。原机的分区定位、配置写入和切换脚本未公开。

- [核对启动快照](Tools/核对启动快照.command) 检查升级前正在运行的系统快照和启动目标。
- [检查启动](Tools/检查启动.command) 读取启动日志，列出 APFS、图形初始化和可用的计时信息。
- [检查 Wi-Fi 与隔空投送](Tools/检查WiFi与隔空投送.command) 查看驱动、系统接口与 AWDL 状态。驱动加载成功不代表已经完成双向传输。

在仓库根目录运行 `shasum -a 256 -c SHA256SUMS` 可核对发布时的 EFI、配置模板和检测脚本。填入本机信息后对应 plist 的摘要会改变。
