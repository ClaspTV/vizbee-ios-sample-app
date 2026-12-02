#!/bin/bash
# iOS app startup (first 30 s after launch), round by round, builds in rotating order: the build is installed over the
# previous one (not uninstalled, so the Local Network permission stays granted), then Instruments Activity Monitor
# (all processes) records 45 s with the app launched 5 s in. CPU = the app's cumulative CPU time at 30 s after
# launch / 30 s (launch work included); memory = median footprint 25-35 s after launch; mDNSResponder CPU over 0-30 s.
# usage: measure_startup_first30.sh <device udid> <devicectl id> <out dir> <rounds> <label>=<app> ...
DEVICE=$1; DEVICECTL_ID=$2; OUT=$3; ROUNDS=$4; shift 4
TOOLS=$(cd "$(dirname "$0")" && pwd)
source "$TOOLS/device_app.sh"
mkdir -p "$OUT"
builds=("$@"); n=${#builds[@]}
for round in $(seq 1 "$ROUNDS"); do
  for k in $(seq 0 $((n - 1))); do
    build=${builds[$(( (k + round - 1) % n ))]}; label=${build%%=*}; app=${build#*=}
    bundle_id=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")
    stop_app "$DEVICECTL_ID"
    xcrun devicectl device install app --device "$DEVICECTL_ID" "$app" > /dev/null || { echo "$label,$round,FAILED: install"; continue; }
    sleep 10
    trace="$OUT/$label-$round.trace"
    record_trace 45 "$trace" --template 'Activity Monitor' --device "$DEVICE" --all-processes &
    recorder=$!
    sleep 5
    launch=$(/usr/bin/python3 -c 'import time; print(time.time())')
    xcrun devicectl device process launch --device "$DEVICECTL_ID" "$bundle_id" > /dev/null
    alive=no; sleep 31; [ -n "$(app_pid "$DEVICECTL_ID")" ] && alive=yes
    wait "$recorder"
    stop_app "$DEVICECTL_ID"
    sd=""; for a in 1 2 3 4 5; do sd=$(xcrun xctrace export --input "$trace" --toc 2> /dev/null | grep -o '<start-date>[^<]*' | sed 's/<start-date>//'); [ -n "$sd" ] && break; sleep 3; done
    export_table "$trace" activity-monitor-process-live "$trace.xml" || { echo "$label,$round,FAILED: export"; continue; }
    /usr/bin/python3 -I - "$TOOLS" "$trace.xml" "$sd" "$launch" "$label" "$round" "$alive" <<'PY' | tee -a "$OUT/startup.csv"
import datetime, statistics, sys
sys.path.insert(0, sys.argv[1])
from activity_rows import rows
xml, sd, launch, label, rnd, alive = sys.argv[2:8]
t0 = datetime.datetime.fromisoformat(sd).timestamp()
lr = float(launch) - t0
s = {}
for p, t, cpu, mem, th, ports in rows(open(xml).read()):
    s.setdefault(p, []).append((t, cpu, mem))
app = sorted(s.get('VizbeeDemo', []))
if not app:
    print(f"{label},{rnd},FAILED: no app samples"); sys.exit()
at30 = [x for x in app if x[0] <= lr + 30]
carried = ''
if not at30:
    print(f"{label},{rnd},FAILED: no samples"); sys.exit()
t, cpu, _ = at30[-1]
mem = [x[2] for x in app if lr + 25 <= x[0] <= lr + 35]
if t < lr + 25:
    if alive != 'yes':
        print(f"{label},{rnd},FAILED: app not running at 30 s"); sys.exit()
    carried = f",carried_from={t - lr:.1f}s"
    t = lr + 30
    mem = [at30[-1][2]]
md = sorted(s.get('mDNSResponder', []))
mw = [x for x in md if lr <= x[0] <= lr + 30]
mcpu = 100 * (mw[-1][1] - mw[0][1]) / (mw[-1][0] - mw[0][0]) if len(mw) > 1 else float('nan')
print(f"{label},{rnd},cpu_pct={100 * cpu / (t - lr):.2f},cpu_s={cpu:.2f},at={t - lr:.1f}s,first_sample={app[0][0] - lr:.1f}s,"
      f"mem_mb={statistics.median(mem):.1f},mdns_cpu_pct={mcpu:.2f}{carried}")
PY
  done
done
echo "done $(date +%T)"
