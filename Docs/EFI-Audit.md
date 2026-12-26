# Dell OptiPlex 7080 SFF · 04 版 EFI 检查报告

2026-12-26 · macOS Tahoe 26.7.5（25G450，Darwin 25.6.0）· i5-10600K，6 核 12 线程 · Radeon RX 560 4 GB · iMac20,2

**建议保留目前可启动的 04 版。** 最有价值的两项工作是验证启动阶段 TRIM 的影响，以及按本机插口重做 USB 映射。此次仅检查并保存这份报告，未改 EFI、NVRAM、磁盘分区、文件保险箱、路由器或系统设置。实测隔空投送双方均无法发现对方。本报告未收录设备序列号、账户、网卡地址、恢复密钥或卷 UUID。

## 1　启动耗时有直接证据

系统卷在 disk3 容器上，对应本次启动的 disk2s6，物理盘是 UMIS RPJYJ1T24MLR1HWY。以下取自内核的 APFS 日志，时间为扫描结束的本地时间，单位为秒。选择了有系统根设备记录的 5 次启动。没有把同一次启动中第一次快速扫描的 “no trims” 误当成整次启动没有 TRIM。

| 日志时间 | 系统盘 APFS 扫描 | 其中 TRIM | 另一容器 disk4 的 TRIM |
| --- | ---: | ---: | ---: |
| 14:12:15 | 26.30 | 26.02 | 0.80 |
| 14:16:51 | 26.87 | 26.58 | 0.83 |
| 14:20:24 | 27.23 | 26.96 | 0.81 |
| 14:42:44 | 19.59 | 19.35 | 0.88 |
| 15:26:07 | 26.32 | 26.08 | 0.82 |

最后一次启动在 15:25:41.584 找到根设备，15:26:07.984 扫描结束，内核报告处理了 216,615 个空闲区段。随后才出现本次检索到的 diskarbitrationd 和 kernelmanagerd 首条记录。AMD 创建首个显示接口约 0.69 秒。日志缺少完整的登录窗口计时，无法精确给出开机总时长。**TRIM 是反复出现的大项，不能据此承诺关掉就一定快 26 秒。** 在 04 版写入前已经有相同现象。

- 当前 `Kernel → Quirks → SetApfsTrimTimeout = -1`，沿用系统行为。按 [OpenCore 1.0.8 手册](https://github.com/acidanthera/OpenCorePkg/blob/1.0.8/Docs/Configuration.pdf) 的 SetApfsTrimTimeout 条目，macOS 12 以后不能用正数指定超时。设为 `0` 尝试跳过启动挂载时的 TRIM，日常运行时的 TRIM 不受此项影响。跳过会少一次启动时的空闲块回收机会，先对照验证再决定是否长期使用。另有[不同平台的慢启动排查案例](https://www.reddit.com/r/hackintosh/comments/sfqhcc/)使用相同内核指标。
- 文件保险箱已开启，检查中进度从 41% 增至 51% 以上。建议等加密完成，核实 [Apple 账户或恢复密钥](https://support.apple.com/zh-cn/guide/mac-help/mh11785/mac)确实可用，再用独立可启动 U 盘复制 04 版。先原样启动两次，再只把上项改为 0 启动两次，用[检查启动.command](../Tools/检查启动.command) 比较本次启动数据。脚本末尾的“原系统对照值”是历史记录。不要混用 01 或 02 版的 plist。
- `Misc → Boot → Timeout = 5` 仅在等待自动选择时增加约 5 秒，按回车可以提前结束。日后可单独缩为 2 或 3 秒，保留 OpenCore 选单和应急入口。当前 `TakeoffDelay`、`DisplayDelay`、`ExitBootServicesDelay` 均为 0，`Debug → Target = 3` 没有启用文件日志。
- 两块 NVMe 均显示 SMART Verified、TRIM 支持。本次内核初始化出现 4 条 AppleNVMe Assert failed，未从这些记录定位到具体硬盘。所查启动片段未见磁盘 I/O 超时或重置证据。不能把断言等同于硬盘故障，也不能把 SMART 通过视为完整健康测试。若有掉盘、卡死或 I/O 错误，优先备份并核查固件、介质错误和温度。[NVMeFix](https://github.com/acidanthera/NVMeFix) 主要处理电源管理，暂不因 TRIM 时间长而添加。

## 2　USB 需要按 SFF 实机重新核对

`UTBMap.kext` 的 XHC 条目实际列出 HS01–HS16 和 SS01–SS10 共 26 个逻辑端口。IORegistry 同样枚举出 26 个，`XhciPortLimit=true` 正在配合这份映射使用。这里统计的是逻辑端口，同一物理 USB 3 插口可能同时占一个 HS 和一个 SS。

| 实机证据 | 对调整的影响 |
| --- | --- |
| HS05、HS06 当前有外设，HS14 上是板载 Intel 蓝牙，类型 255 | 应保留这三个路径，HS14 保持内部类型。未插设备的口仍需实测 |
| HS02、SS02 标为 Type-C 类型 9 | 从两面插入测试，再确认是否共用同一组 SS |
| HS04 标为内部而 SS04 标为外部，HS07 标为 USB 2 而 SS07 标为 USB 3 | 作为复核线索，不能只凭同编号断定物理配对 |
| 启动时 XHC 记录 6 条 unsupported speed mantissa | 仍需插 USB 3 设备查实际协商速度，日志本身不能证明降速或归因于映射 |

[OpenCore 1.0.8 手册的 XhciPortLimit 条目](https://raw.githubusercontent.com/acidanthera/OpenCorePkg/1.0.8/Docs/Configuration.tex)建议每个控制器最多使用 15 个逻辑端口。新版本[改进了对 Tahoe 的兼容](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.7)，仍建议按实机精简。先用测试机 Win11 和 [USBToolBox](https://github.com/USBToolBox/tool) 逐口测试前后 USB 2、USB 3、Type-C 正反面和内部设备，生成新映射后，才在测试 EFI 中同时关闭 XhciPortLimit。需验证键鼠、文件保险箱解锁、外置盘速率、蓝牙、睡眠和唤醒。**不要在这份 26 口映射上直接关补丁。**

[webleon 的 7080 MT 案例](https://github.com/webleon/Hackintosh-OptiPlex-7080-MT) 舍弃 HS09、HS10，[btwise 的 7080 系列案例](https://github.com/btwise/Hackintosh-Dell-OptiPlex-7080-Series) 把蓝牙接到 HS09。另一个[仓库名带 SFF 的案例](https://github.com/xiecang/Hackintosh-OptiPlex-7080-SFF/blob/main/README.md)正文机型也是 Tower。这台电脑的蓝牙在 HS14，不能照抄。没有找到可验证的同机箱、同网卡、同系统版本的完整端口表。

## 3　安全、引导和双系统

| 当前设置 | 判断和建议 |
| --- | --- |
| UEFI → APFS → MinDate 和 MinVersion 均为 -1 | 允许过旧的 APFS 驱动，是可明确收紧的一项。若只需启动 Sequoia 和 Tahoe，建议在测试 EFI 中一起恢复为 0，使用官方默认门槛。验证系统、恢复和安装器条目能被识别 |
| ScanPolicy=0，Ext4Dxe.efi 已启用 | 扫描范围宽。当前内置盘未见 Linux 文件系统。如果确实不依赖 Linux，Ext4Dxe 可以单独停用。收紧扫描前要确认 Windows、恢复、安装器和 U 盘仍可见。无证据表明它造成 26 秒延迟 |
| SecureBootModel=Disabled，revpatch=sbvmm，RestrictEvents 已加载 | Apple Secure Boot 模拟未启用。SIP 和 authenticated root 均开启，当前系统快照已密封。这几项功能不同。当前能升级进入 Tahoe，不建议为了套模板直接改成 Default，或同时移除更新参数。参考 [RestrictEvents](https://github.com/acidanthera/RestrictEvents) 和 [Tahoe 社区实机配置](https://github.com/perez987/macOS-26-Tahoe-on-Z390-with-OpenCore) |
| UpdateSMBIOSMode=Create，CustomSMBIOSGuid=false | 若经 Dell F12 直接启动 Windows，可维持。若经 OpenCore 启动 Windows，可能向它呈现修改后的机器信息。出现 OEM 软件或激活异常时，再考虑配套测试 Custom 和 true。该组合只隔离 SMBIOS，不隔离 ACPI |
| FAT32 的 disk2s5 卷名为 EFI，但 GPT 类型是 Microsoft Basic Data | 本次核查的 OpenCore 文件在这里。disk2s1 是另一 EFI 分区，系统盘同盘还有 Win11。仅靠卷名和版本号无法证明固件实际选择的完整路径。保留现状，备份时按内容核对。不要格式化或直接改分区类型 |
| Vault=Optional，UEFI Shell 和 Reset NVRAM 可从辅助菜单访问 | 便于救援，有物理访问能力的人也可使用。OpenCore Vault、Apple Secure Boot、FileVault 是不同功能。内置 OC/8265.BAK 只是旧配置，不能替代独立启动盘或用户数据备份 |

上述选项依据 [OpenCore 1.0.8 官方说明](https://github.com/acidanthera/OpenCorePkg/blob/1.0.8/Docs/Configuration.pdf) 的 APFS、Security、UpdateSMBIOSMode 及安全配置章节。只读工具放在 Tools 目录，绑定原机分区的写入工具不随仓库发布。

## 4　显卡、CPU、音频和 ACPI

- **显卡**　RX 560 正在通过 DisplayPort 驱动主显示器，Metal 2 和 AMD 加速器可见。IGPU 的 `0300C89B` 对应 `0x9BC80003`，符合 [WhateverGreen 核显手册](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md) 的无显示输出配置。IntelFramebufferController、IntelAccelerator 已挂载，适合当前独显输出方式。未对实际编解码做性能测试，主板视频口也未验证。
- **处理器与机型**　`plugin-type=1`、X86PlatformPlugin 已挂载，`machdep.xcpm.mode=1`，加载 1 组向量，虚拟化支持可见。[Dortania Comet Lake 指南](https://dortania.github.io/OpenCore-Install-Guide/config.plist/comet-lake.html) 常将这颗六核心 CPU 配 iMac20,1。现用 iMac20,2 不是典型搭配，但未见 CPU 电源管理缺失的证据。保留现有身份，勿为此重生成序列号。当前 SetupVirtualMap=false、ProtectUefiServices=true 等也符合该代常见配置。
- **音频**　系统报告只枚举到 2 声道 DP 输出，没有内置模拟输入、输出。此系统未发现 AppleHDA.kext，EFI 也没有 AppleALC。若需要主板耳麦或麦克风，单补 AppleALC 通常不够。优先考虑 USB 音频设备，继续使用 DP 则无需调整。参考 [Tahoe 板载声卡案例](https://github.com/perez987/AppleHDA-gone-on-macOS-26-Tahoe)。
- **ACPI**　7 份 SSDT 的表头长度和校验和均通过，EC、USBX 供电属性、PR00、RTC、HPET、XSPI 可见。开机片段未见明确 ACPI 异常。5 个二进制补丁中，TIMR、RTC、HPET 和 OSID 四项没有限定表签名，Count=0 意味着替换所有匹配。尤其是 `OSID → XSID` 的注释提到 XOSI，但配置中没有相应 `_OSI → XOSI` 或 SSDT-XOSI。先取得本机当前 BIOS 原始 DSDT/SSDT 核对命中数与用途，再决定是否删除或收窄。未拿到原始表，不能证明误改。不要单独删除 HPET 的重命名而保留配套 SSDT，也不要照抄其他机型的 BIOS 偏移。
- **睡眠**　系统当前 `sleep=0`，自动整机睡眠关闭，`hibernatemode=3`，OpenCore 的 `HibernateMode=None` 不做休眠检测。本次开机 Sleep、Wake 计数为 0，无法判定睡眠或断电深度恢复是否可靠。`PowerTimeoutKernelPanic=true` 会抑制特定电源切换超时导致的内核恐慌，不能说明电源切换一定正常。先完成 USB 核对，再独立测试睡眠唤醒。

## 5　完整性记录

- NVRAM 版本为 `REL-108-2026-09-27`，实际启动参数与内置配置相符。内置目录与 04 工作副本逐文件比较，仅多出 `OC/8265.BAK`，其内容与 02 备份一致。比较排除了 Finder 元数据。与 02 的配置差异仅在 Kernel/Add、NVRAM/Add。
- 以下记录针对本机原配置，发布模板移除了机器标识。plutil 与 1.0.8 自带 ocvalidate 均通过。这只证明结构及相应规则通过，不保证每个硬件端口正常。
- BOOTx64、OpenCore、OpenRuntime、OpenCanopy、ResetNvramEntry、Ext4Dxe、OpenShell 与 [1.0.8 RELEASE](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) 逐字节一致，HfsPlus 与 [OcBinaryData](https://github.com/acidanthera/OcBinaryData) 一致。
- 共 16 项 Kernel/Add，启用 14 项，其中 13 项有可执行文件且本次已加载，另 1 项为无二进制的 UTBMap。已核对文件路径、x86_64、启用项目之间的声明依赖顺序。核对了 Lilu 1.7.2、VirtualSMC 1.3.8 及其三个传感器、WhateverGreen 1.7.1、RestrictEvents 1.1.6、BlueToolFixup 2.7.2 和 IntelMausi 1.0.8 的发布包二进制。没有证据支持整套更换引导。
- 后续测试顺序建议为完成加密和核实备份、单独对比启动 TRIM、实测 USB、单独收紧 APFS 门槛，最后再视实际需要调整选单和双启动。此报告未执行上述改动。
