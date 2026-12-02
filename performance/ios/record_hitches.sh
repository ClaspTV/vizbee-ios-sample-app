#!/bin/bash
#
#  record_hitches.sh
#
#  Frame hitches while the home list is scrolled by hand, counted by Instruments (Animation Hitches), on the sample
#  app already running in front on the device. The recording attaches to the app for 40 s: start scrolling about 5 s
#  after it starts and keep scrolling until it stops. Instruments keeps only part of the frames (about 20-30 s of a
#  40 s recording), so only the frames it kept are counted (see hitches_summary.py).
#  Start the next recording only after this script returns: a recording started while the previous trace is still
#  being exported fails ("could not lock kperf") and saves no frames.
#
#  Usage: ./record_hitches.sh <device udid> <output base, e.g. results/hitches/no-sdk-1> [profile]
#  "profile" adds Time Profiler to the recording; profile_hitches.py <output base> then shows what the app's main
#  thread was doing during each hitch.
#
set -u
DEVICE=$1; BASE=$2; MODE=${3:-}
DIR=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$(dirname "$BASE")"; rm -rf "$BASE.trace"
EXTRA=(); [ "$MODE" = profile ] && EXTRA=(--instrument 'Time Profiler')
xcrun xctrace record --template 'Animation Hitches' "${EXTRA[@]}" --device "$DEVICE" --attach VizbeeDemo \
    --time-limit 40s --output "$BASE.trace" > "$BASE.rec.log" 2>&1 || { echo "recording failed, see $BASE.rec.log"; exit 1; }
/usr/bin/python3 -I "$DIR/hitches_summary.py" "$BASE" ${MODE:+--$MODE}
