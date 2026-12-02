#!/usr/bin/python3 -I
"""What the app's main thread did during each hitch, from a record_hitches.sh <base> profile recording.

Maps Time Profiler main-thread samples (1 ms each) to the hitch windows and lists the symbols seen inside them. If
the main thread is mostly idle inside the hitch windows, the hitches come from the render server or GPU, not the app.

Usage: profile_hitches.py <output base>   (needs <base>.hitches-lifetime-interval.xml and <base>.time-profile.xml,
       written by hitches_summary.py <base> --profile)
"""
import sys, collections, xml.etree.ElementTree as ET
b = sys.argv[1]
def rows(p):
    ids = {}
    for r in ET.parse(p).getroot().iter('row'):
        for e in r.iter():
            if 'id' in e.attrib: ids[e.attrib['id']] = e
        yield [ids[c.attrib['ref']] if 'ref' in c.attrib else c for c in r], ids
hit = []
for r, _ in rows(b + '.hitches-lifetime-interval.xml'):
    s = int(r[0].text); hit.append((s, s + int(r[1].text), int(r[7].text) / 1e6))
def frames(bt, ids):
    out = []
    for f in bt.iter('frame'):
        if 'ref' in f.attrib: f = ids[f.attrib['ref']]
        out.append(f.attrib.get('name', '?'))
    return out
tot = collections.Counter(); inh = collections.Counter(); main_all = main_hit = 0; procs = collections.Counter(); leaf_hit = collections.Counter()
for r, ids in rows(b + '.time-profile.xml'):
    t = int(r[0].text); th = r[1].attrib.get('fmt', ''); pr = r[2].attrib.get('fmt', '')
    procs[pr.split(' ')[0]] += 1
    if 'VizbeeDemo' not in pr or 'Main Thread' not in th: continue
    st = r[6] if len(r) > 6 else None
    fr = frames(st, ids) if st is not None else []
    inside = any(a <= t <= z for a, z, _ in hit)
    main_all += 1; main_hit += inside
    for n in set(fr):
        tot[n] += 1
        if inside: inh[n] += 1
    if inside and fr: leaf_hit[fr[0]] += 1
win = sum(z - a for a, z, _ in hit) / 1e9
print(f"hitches={len(hit)} hitch-frame windows={win:.2f}s main-thread samples total={main_all} (1 ms each) inside hitch frames={main_hit}")
print("samples by process (all threads):", procs.most_common(6))
print("top inclusive symbols inside hitch frames:")
for n, c in inh.most_common(45): print(f"  {c:5d}  {n[:150]}")
print("top leaf symbols inside hitch frames:")
for n, c in leaf_hit.most_common(15): print(f"  {c:5d}  {n[:150]}")
