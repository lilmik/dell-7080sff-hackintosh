#!/bin/zsh
# 只读检查。不要把控制台输出中的个人信息发到公共论坛。
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
if ! command -v python3 >/dev/null; then
  echo "此工具需要 Python 3，不影响 EFI 启动。"
  exit 1
fi
python3 - <<'PY'
import datetime, json, os, plistlib, re, subprocess as sp, time
def run(*args):
    return sp.run(args, text=True, capture_output=True).stdout.strip()
now=time.time()
start=int(re.search(r'sec = (\d+)',run('/usr/sbin/sysctl','-n','kern.boottime'))[1])
uuid=run('/usr/sbin/sysctl','-n','kern.bootsessionuuid').lower()
ts=lambda t: datetime.datetime.fromtimestamp(t).strftime('%Y-%m-%d %H:%M:%S')
info=plistlib.loads(sp.check_output(['/usr/sbin/diskutil','info','-plist','/']))
root=info.get('APFSContainerReference','')
print("macOS",run('/usr/bin/sw_vers','-productVersion'),run('/usr/bin/sw_vers','-buildVersion'),"  系统容器",root)
print('OCLP 根补丁记录', '存在' if os.path.exists('/System/Library/CoreServices/OpenCore-Legacy-Patcher.plist') else '未发现')
print(run('/usr/bin/csrutil','status').splitlines()[0], run('/usr/bin/csrutil','authenticated-root','status'))
print('已载入的网络和更新组件')
for ln in run('/usr/bin/kmutil','showloaded').splitlines():
    m=re.search(r'\b([a-zA-Z0-9.]+\.(?:AirportItlwm|itlwm|ForbiddenItlwm|IntelMausi|RestrictEvents|IntelBluetoothFirmware|BlueToolFixup|IntelBTPatcher)) \(([^)]+)\)',ln,re.I)
    if m: print(' ',m[1],m[2])
print('正在读取本次开机前几分钟的日志…',flush=True)
pred='''(process == "kernel" AND (eventMessage CONTAINS "scan took" OR eventMessage BEGINSWITH "Darwin Kernel Version")) OR
(process == "WindowServer" AND (eventMessage CONTAINS "Creating FB" OR eventMessage CONTAINS "Created FB" OR eventMessage CONTAINS "(reg) gpu")) OR
(process == "loginwindow" AND eventMessage CONTAINS "LoginwindowUIShown")'''
rows=[]
args=['/usr/bin/log','show','--style','ndjson','--start',ts(start-40),'--end',ts(min(now,start+200)),'--predicate',pred]
proc=sp.Popen(args,stdout=sp.PIPE,text=True)
for ln in proc.stdout:
    try: d=json.loads(ln)
    except ValueError: continue
    if not d.get('eventMessage') or 'machTimestamp' not in d: continue
    if uuid and d.get('bootUUID',uuid).lower()!=uuid: continue
    rows.append((d['machTimestamp']*1e-9,d['eventMessage']))
if proc.wait(): print('日志读取失败，可检查终端的日志读取权限。')
begin=login=fb=None
gpu='未识别'
timed=set()
for t,msg in sorted(rows):
    if 'Darwin Kernel Version' in msg: begin=t
    if 'scan took' in msg:
        record=re.search(r'(disk\d+) scan took ([.\d]+) s(, trims took ([.\d]+) s| \(no trims\))',msg)
        if record and (not root or record[1]==root):
            print(record[1],'APFS 扫描',record[2],'秒，TRIM',record[4] or '本次扫描未执行')
    if '(reg) gpu' in msg:
        gpu='Intel 核显' if '8086.' in msg else 'AMD 独显' if '1002.' in msg else '其他显卡'
        fb=None
    if 'Creating FB 1 of' in msg: fb=t
    if 'Created FB 1 of' in msg and fb is not None and gpu not in timed:
        print(gpu,'创建首个显示接口耗时 %.2f 秒'%(t-fb))
        timed.add(gpu)
    if 'LoginwindowUIShown' in msg and login is None: login=t
if begin is not None and login is not None: print('内核启动至登录界面 %.2f 秒（不含主板自检及 OpenCore）'%(login-begin))
else: print('日志中没有完整的计时事件。缺失的数据不能按零秒计算。')
PY
