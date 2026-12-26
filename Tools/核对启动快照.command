#!/bin/zsh
# 只读取系统卷、快照和安全状态，不改动 EFI、NVRAM 或启动目标。
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
python3 - <<'PY'
import plistlib, subprocess as sp, pathlib, sys
def read(*cmd):
    return sp.check_output(cmd,text=True).strip()
def disk(*args):
    return plistlib.loads(sp.check_output(['/usr/sbin/diskutil',*args]))
print('当前版本',read('/usr/bin/sw_vers','-productVersion'),read('/usr/bin/sw_vers','-buildVersion'))
vol=disk('info','-plist','/')
current=vol.get('APFSSnapshotUUID','')
snaps=disk('apfs','listSnapshots','/','-plist')['Snapshots']
marked=[s for s in snaps if s.get('RootTo')]
booted=[s for s in snaps if current and s.get('SnapshotUUID')==current]
print('正在运行',vol.get('APFSSnapshotName','未识别'))
print('指定启动',', '.join(s['SnapshotName'] for s in marked) or '没有单独指定的快照')
sealed=any(' on / (' in x and 'sealed' in x.split(' on / (')[-1].replace(')','').split(', ') for x in read('/sbin/mount').splitlines())
oclp=pathlib.Path('/System/Library/CoreServices/OpenCore-Legacy-Patcher.plist').is_file()
print('当前挂载的快照有签名封印' if sealed else '未确认当前快照有签名封印')
print('OCLP 根补丁记录存在' if oclp else '当前快照未见 OCLP 根补丁记录')
print(read('/usr/bin/csrutil','status').splitlines()[0])
print(read('/usr/bin/csrutil','authenticated-root','status'))
if len(booted)!=1 or len(marked)>1:
    sys.exit('无法确定快照关系。暂缓升级。')
if marked and marked[0]['SnapshotUUID']!=current:
    sys.exit('快照冲突仍在。请暂缓安装。还原旧补丁启动目标后，用 02 有线配置再次检查。')
if oclp or not sealed or not booted[0]['SnapshotName'].startswith('com.apple.os.update-'):
    sys.exit('当前没有确认从原生签名系统启动。请先用 OCLP 还原旧补丁，再从 02 启动。')
print('未发现这次的快照冲突。仍需确认系统备份可用、SIP 与 authenticated root 已开启，并以安装器检查为准。')
PY
