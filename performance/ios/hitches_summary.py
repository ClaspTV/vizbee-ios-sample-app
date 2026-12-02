#!/usr/bin/python3 -I
"""Counts frame hitches in an Animation Hitches recording (record_hitches.sh <base> writes <base>.trace).

Exports the hitches and display-surface-swap tables (retrying, because xctrace export can fail right after a
recording) and counts only the frames Instruments kept: from the first to the last presented frame. Moving time is
the sum of gaps between presented frames that are 100 ms or shorter (the screen was changing). Prints frames, moving
time, hitches, total hitch time, the worst hitch and the hitch time ratio (ms of hitch per s of moving time).
Apple's bands for the ratio: below 5 good, 5-10 warning, above 10 bad.

Usage: hitches_summary.py <output base> [--profile]   (--profile also exports the time-profile table)
"""
import os, subprocess, sys, time, xml.etree.ElementTree as ET

def export(base, schema):
    out = f"{base}.{schema}.xml"
    for _ in range(5):
        with open(out, "w") as f:
            subprocess.run(["xcrun", "xctrace", "export", "--input", base + ".trace", "--xpath",
                            f'/trace-toc/run[@number="1"]/data/table[@schema="{schema}"]'], stdout=f, stderr=subprocess.DEVNULL)
        if os.path.getsize(out) > 0:
            return out
        time.sleep(3)
    sys.exit(f"could not export {schema} from {base}.trace")

def rows(path):
    ids = {}
    for r in ET.parse(path).getroot().iter("row"):
        for e in r.iter():
            if "id" in e.attrib:
                ids[e.attrib["id"]] = e
        yield [ids[c.attrib["ref"]] if "ref" in c.attrib else c for c in r]

base = sys.argv[1]
swaps = sorted(int(r[0].text) / 1e9 for r in rows(export(base, "display-surface-swap")))
if not swaps:
    sys.exit("no frames in the recording")
moving = sum(b - a for a, b in zip(swaps, swaps[1:]) if b - a <= 0.1)
hitches = [(int(r[0].text) / 1e9, int(r[7].text) / 1e6) for r in rows(export(base, "hitches-lifetime-interval"))]
hitches = [h for h in hitches if swaps[0] <= h[0] <= swaps[-1]]
total = sum(ms for _, ms in hitches)
if "--profile" in sys.argv:
    export(base, "time-profile")
print(f"frames={len(swaps)} from {swaps[0]:.1f}s to {swaps[-1]:.1f}s moving={moving:.1f}s hitches={len(hitches)} "
      f"hitch_ms={total:.0f} worst_ms={max((ms for _, ms in hitches), default=0):.0f} "
      f"HITCH_RATIO={total / moving if moving else 0:.1f}ms/s")
print("hitches (s, ms):", [(round(t, 1), round(ms)) for t, ms in hitches])
