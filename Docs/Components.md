# 组件来源

本次以原机 04 版为基准。其余配置仅切换加载项和启动参数。第三方组件保留各自的版权和许可，收集到的上游许可原文放在 [Licenses](../Licenses/) 目录。下面的链接指向组件的上游项目或对应版本。未确认构建提交的组件仅列实机报告的版本号。

| 组件 | 版本与来源 | 说明 |
| --- | --- | --- |
| OpenCorePkg | [1.0.8 RELEASE](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) | BOOTx64、OpenCore、OpenRuntime、ResetNvramEntry、OpenCanopy、Ext4Dxe、OpenShell |
| HfsPlus 与界面资源 | [OcBinaryData](https://github.com/acidanthera/OcBinaryData) | HfsPlus 文件已核对，资源沿用原机 |
| Lilu | [1.7.2](https://github.com/acidanthera/Lilu/releases/tag/1.7.2) | 扩展基础组件 |
| VirtualSMC | [1.3.8](https://github.com/acidanthera/VirtualSMC/releases/tag/1.3.8) | 含 SMCDellSensors、SMCProcessor、SMCSuperIO |
| WhateverGreen | [1.7.1](https://github.com/acidanthera/WhateverGreen/releases/tag/1.7.1) | 显卡配置 |
| RestrictEvents | [1.1.6](https://github.com/acidanthera/RestrictEvents/releases/tag/1.1.6) | 沿用 revpatch=sbvmm |
| IntelMausi | [1.0.8](https://github.com/acidanthera/IntelMausi/releases/tag/1.0.8) | 有线网络 |
| USBToolBox | [1.2.0](https://github.com/USBToolBox/kext/tree/1.2.0) | 搭配原机 UTBMap 1.1 |
| IntelBluetoothFirmware、IntelBTPatcher | [2.5.0](https://github.com/OpenIntelWireless/IntelBluetoothFirmware) | 沿用原机版本，04 默认关闭 IntelBTPatcher |
| BlueToolFixup | [BrcmPatchRAM 2.7.2](https://github.com/acidanthera/BrcmPatchRAM/releases/tag/2.7.2) | 蓝牙辅助 |
| ForbiddenItlwm、BTLEAdvFixup | [0.8.0-alpha.2 与 0.9.15](https://github.com/retropineaple/ForbiddenItlwm/releases/tag/v0.8.0-alpha.2) | Tahoe 版，限定 Darwin 25.x |
| itlwm | [2.3.0](https://github.com/OpenIntelWireless/itlwm/releases/tag/v2.3.0) | 仅在 03 备用配置启用 |

Intel 固件相关条款见 [Wi-Fi](../Licenses/Intel-WiFi-firmware.txt) 和 [Bluetooth](../Licenses/Intel-Bluetooth-firmware.txt)。无线固件和驱动二进制均未修改。ACPI 及 USB 端口表按这台电脑原来的内容保留，硬件差异与后续建议见 [检查报告](EFI-Audit.md)。
