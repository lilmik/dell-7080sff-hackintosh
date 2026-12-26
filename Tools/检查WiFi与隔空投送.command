#!/usr/bin/env python3
"""只读。仅展示驱动状态和无线信道。"""
import json, re, subprocess

def query(*args):
    try:
        p=subprocess.run(args, capture_output=True, timeout=18)
        if p.returncode == 0:
            return p.stdout.decode(errors='replace').strip()
    except (OSError,subprocess.TimeoutExpired):
        pass
    return ''

def check():
    print('Dell 7080 SFF  ·  AC 8265  ·  本次启动检查')
    print('macOS',query('/usr/bin/sw_vers','-productVersion'),query('/usr/bin/sw_vers','-buildVersion'))
    args=set(query('/usr/sbin/sysctl','-n','kern.bootargs').split())
    required={'-btleadv','-itlawdliwm','-itlawdliwmtx','-itlawdliwmawsync'}
    active=required.issubset(args)
    print('隔空投送启动参数', '齐全' if active else '未启用或不完整')
    if '-btlenoscan' in args:
        print('蓝牙 4 备用参数已启用')
    loaded=query('/usr/bin/kmutil','showloaded')
    loaded_names=set(re.findall(r'\s([\w.]+)\s+\([0-9]',loaded))
    forbidden='com.retropineaple.ForbiddenItlwm'
    fixup='com.retropineaple.BTLEAdvFixup'
    btpatch='com.zxystd.IntelBTPatcher'
    if loaded_names:
        for k in (forbidden,fixup,'com.zxystd.IntelBluetoothFirmware','as.acidanthera.BlueToolFixup',btpatch,'com.zxystd.itlwm'):
            print('已加载' if k in loaded_names else '未加载', k.split('.')[-1])
        if {fixup,btpatch}.issubset(loaded_names):
            print('警告，两个蓝牙补丁同时加载。请切回原版有线配置。')
    else:
        print('本次无法读取已加载的内核扩展。')
    if not active and forbidden not in loaded_names:
        print('当前内核没有使用 04 隔空投送配置。刚写入 EFI 时需正常重启一次。')
    elif active and loaded_names and not {fixup,forbidden}.issubset(loaded_names):
        print('本次已传入参数，但无线或蓝牙补丁未加载。')
    ports=query('/usr/sbin/networksetup','-listallhardwareports')
    match=re.search(r'(?:Wi-Fi|AirPort|无线局域网)[^\n]*\n[^\n]*?\b(en\d+)\b',ports)
    if match:
        dev=match[1]
        state=re.search(r'status:\s*(\w+)',query('/sbin/ifconfig',dev))
        print('Wi-Fi 接口',dev,state[1] if state else '')
    else:
        print('尚未识别到系统 Wi-Fi 接口')
    try:
        state=json.loads(query('/usr/sbin/system_profiler','SPBluetoothDataType','-json','-detailLevel','mini'))['SPBluetoothDataType'][0]['controller_properties']['controller_state']
        print('蓝牙',{'attrib_on':'开启','attrib_off':'关闭'}.get(state,'状态未知'))
    except (ValueError,KeyError,IndexError,TypeError):
        print('无法读取蓝牙开关状态')
    prefs=query('/usr/bin/defaults','read','com.apple.sharingd','DiscoverableMode')
    print('隔空投送接收偏好',{'Contacts Only':'仅限联系人','Off':'关闭','Everyone':'所有人'}.get(prefs,'未读到'))
    awdl=query('/sbin/ifconfig','awdl0')
    print('awdl0', '存在' if awdl else '未检测到')
    reg=query('/usr/sbin/ioreg','-l','-w0')
    data=dict(re.findall(r'"(ItlwmAWDL(?:InterfaceBuild|BuildCheck)|ITLAWDLCoex(?:Stage|Added|Channel|FaultReason|Faults)|BTLEAdvHookRouted)"\s*=\s*"?([A-Za-z0-9_.-]{1,80})',reg))
    for key in sorted(data):
        print(key, data[key])
    stage=data.get('ITLAWDLCoexStage','')
    if active:
        if stage=='shared-phy-tx-rx':
            print('AWDL 收发已启动。请在访达与 iPhone 互传小文件，确认两个方向都能完成。')
            if data.get('ITLAWDLCoexChannel') not in ('149','44'):
                print('若搜不到设备，可试用当地允许的 5 GHz 信道 149 或 44。')
        elif stage.startswith('unsupported-') or stage=='unverified-build':
            print('驱动未确认当前硬件、固件或系统版本，建议先切换到仅 Wi-Fi。')
        elif 'fault' in stage:
            print('驱动报告故障。建议切回仅 Wi-Fi，重启后再检查。')
        else:
            print('尚未确认 AWDL 双向收发。请连接 Wi-Fi、打开蓝牙，等待一分钟后复查。')
        if prefs=='Off':
            print('请在访达的隔空投送页面开启接收。')
    print('检查结束。未更改任何设置。')
if __name__=='__main__':
    check()
