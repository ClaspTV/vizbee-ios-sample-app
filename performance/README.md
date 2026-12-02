# SDK performance measurement on iOS

This folder holds the scripts that measure what a cast SDK costs an iOS app on a real device. The method shared by all platforms (the builds, the metrics, the rules that keep runs comparable, the results format) is in [SDK Performance Measurement](performance-measurement.md). This page covers setting up and running the iOS scripts, either all together or one metric at a time.

The same measurements for the other platforms live with their sample apps, on the `performance/tools` branch of each:
- Android: [`ClaspTV/vizbee-android-sample-app`](https://github.com/ClaspTV/vizbee-android-sample-app/blob/performance/tools/performance/README.md)
- Fire TV: [`ClaspTV/vizbee-ftv-atv-demo-app`](https://github.com/ClaspTV/vizbee-ftv-atv-demo-app/blob/performance/tools/performance/README.md)

## Builds

All the measurements compare builds of this sample app that differ only in the SDK they contain. Each build is on its own branch:

| Branch | Build |
|---|---|
| `performance/no-sdk` | No SDK (the baseline) |
| `performance/google-cast-sdk` | Google Cast SDK only |
| `performance/vizbee-sdk` | Vizbee SDK, released version (Swift Package Manager) |
| `performance/vizbee-sdk-local` | Vizbee SDK built locally from an SDK branch (see [Unreleased SDK builds](#unreleased-sdk-builds)) |
| `performance/tools` | These scripts and the results summaries |

All the builds share the same screens: a home list of 40 videos without thumbnails (image loading would hide the SDK's cost), no cast bar, and SDK logging off. Each branch also holds the UI tests the scripts drive.

## What there is to run

| Metric | Command |
|---|---|
| Cold launch time | `run.sh --steps launch` |
| Startup: CPU and memory in the first 30 s | `tools/measure_startup_first30.sh` |
| Idle on the home screen: CPU, memory | `run.sh --steps activity` |
| Discovery: CPU, network | `run.sh --steps activity` |
| Hangs over 250 ms | `run.sh --steps hangs` |
| Casting: CPU, memory | `run.sh --steps cast` |
| Memory over repeated cast sessions, leaks | `run.sh --steps leaks,memgraph` |
| Frame drops while scrolling | `ios/record_hitches.sh` (scrolling by hand) |
| Energy | `run.sh --steps energy` (iOS 26 devices) |

## Requirements

- A Mac with Xcode (tested with Xcode 26.3), signed in to an Apple developer team that can sign the sample app.
- `tcpdump` access to `/dev/bpf*` without sudo: install Wireshark's ChmodBPF (it adds you to the `access_bpf` group), then log out and back in.
- The device connected by USB, trusted, with Developer Mode on, Auto-Lock set to Never, unlocked, and on the same Wi-Fi network as the TVs.
- The TVs switched on for the whole run, with automatic standby off. Discovery costs depend on the TVs that answer, so use the same TVs when comparing runs.
- Local Network access allowed for the sample app. All builds share one bundle ID, so allowing it once is enough, as long as builds are installed over each other. Uninstalling the app resets the permission, and the prompt then sits on screen during the measurement.

`xcrun devicectl list devices` lists the devicectl id (the `Identifier` column); the UDID is in Xcode's Devices window.

## All steps

```bash
performance/run.sh --device <device udid> --tv "<TV name>"            # all default steps, about 3.5 hours
performance/run.sh --device <device udid> --tv "<TV name>" --quick    # every step once, to check the setup
performance/run.sh --device <device udid> --out performance/results/<folder> --steps activity,summary   # some steps only
```

`--tv` is part of the TV's name as the cast device list shows it. Both SDKs cast to this TV, so use a Chromecast or a TV with Google Cast built in. The builds and their git refs are in `variants.conf`. Change a ref to a commit to pin it, or add a line to compare another build (for example `performance/vizbee-sdk-local`). The first line is the baseline.

| Step | Metric | Tool | Runs (default) |
|---|---|---|---|
| build | Release builds of every variant, from origin | `xcodebuild build-for-testing` | |
| smoke | Each build launches, sends discovery probes and a TV answers; the run stops otherwise | | 1 |
| launch | Cold launch time | Xcode launch test (`XCTApplicationLaunchMetric`) | 6 rounds of 5 launches |
| launch-phases (optional) | Launch time by phase | Instruments App Launch | 10 |
| activity | Memory, CPU of the app and of mDNSResponder, network traffic: discovery 5–35 s after launch, idle 60–240 s | Instruments Activity Monitor and a packet capture | Vizbee 5, others 3 |
| hangs | Main-thread hangs over 250 ms | Instruments Time Profiler | 3 of 60 s |
| cast | Memory, CPU, threads, ports and network before, during and after casting | `CastSessionTests` with Activity Monitor and a packet capture | Vizbee 3, others 2 |
| leaks | Memory growth per cast session over 10 sessions, leaked memory | `CastSessionTests` with Activity Monitor, then Instruments Leaks | 1 + 1 |
| memgraph | Leaked objects and the classes that grew over 10 sessions | `CastSessionTests/testCastSessionsMemory` with `-enablePerformanceTestsDiagnostics YES` | 1 |
| energy (iOS 26) | Energy per scenario | Instruments Power Profiler | |
| summary | `summary.md` and `summary.csv`: each metric, the difference from no SDK and its 95% range | `tools/summarize.py` | |

Results go to `performance/results/<date>-<device>-iOS-<version>/`. Only `summary.md`, `summary.csv`, `device.json` and `variants.csv` are checked in. Traces, captures and logs stay local:

| File | What it holds |
|---|---|
| `summary.md`, `summary.csv` | The results |
| `device.json`, `variants.csv` | The device, and each build's git ref, commit and package versions |
| `smoke/<build>/discovery.txt` | The device's address and the devices that answered discovery |
| `launch/*.xcresult` | Launch test results; open in Xcode |
| `activity/<build>/run-N.trace`, `.pcap`, `.discovery.txt` | Activity Monitor traces, packet captures, and the devices that answered |
| `hangs/<build>/run-N.trace` | Time Profiler traces |
| `cast/<build>/run-N.trace`, `.pcap`, `.log` | Traces, captures, and the test log with the time of each step (`PERF_MARK` lines) |
| `cycles/<build>/`, `leaks/<build>.trace`, `memgraph/<build>/` | Repeated sessions, Leaks traces, memory graphs (open in Xcode, or run `leaks`, `heap` or `vmmap` on them) |

To see one run over time: `tools/activity_timeline.py [process] < activity/<build>/run-N.trace.xml`.

## Startup, first 30 s

Builds come from `run.sh --steps build` (`results/<run>/build/<label>/Build/Products/Release-iphoneos/VizbeeDemo.app`):

```bash
performance/tools/measure_startup_first30.sh <device udid> <devicectl id> <output dir> 3 \
    no-sdk=<path>/VizbeeDemo.app google-cast-sdk=<path>/VizbeeDemo.app vizbee-sdk=<path>/VizbeeDemo.app
```

It appends one line per launch to `startup.csv`: the app's CPU over the first 30 s (launch work included), memory 25–35 s after launch, and mDNSResponder's CPU.

## Frame drops (hitches) while scrolling

The home list is scrolled by hand. A UI test can't be used for this, because it keeps accessibility active and adds work a user's device doesn't do. Make 4 recordings per build and scenario:

```bash
performance/ios/install_build.sh <devicectl id> <path>/VizbeeDemo.app      # puts the build on screen
performance/ios/record_hitches.sh <device udid> results/hitches/no-sdk-1    # then scroll for 40 s
```

1. Start `record_hitches.sh`, wait about 5 s, then scroll the home list up and down at a normal pace until the recording stops (40 s).
2. It prints the hitch time ratio: ms of hitch per s of scrolling. Apple's bands are below 5 good, 5–10 warning and above 10 bad.
3. Wait for it to return before the next recording.
4. For "while casting", first cast a video from the build and leave it playing on the TV. Then go back to the home list and record.

To check what the app's main thread was doing during the hitches, record with Time Profiler, then map the samples to the hitches:

```bash
performance/ios/record_hitches.sh <device udid> results/hitches/no-sdk-profile profile
/usr/bin/python3 -I performance/ios/profile_hitches.py results/hitches/no-sdk-profile
```

`ios/hitches_summary.py <output base>` re-analyses a saved recording.

An automated alternative is `CastSessionTests/testScrollHitches` and `testCastingScrollHitches`: XCTest's scrolling metric, plus a frame monitor in the app (`PERF_MONITOR=1`). It is useful for comparing builds within one run, but its absolute numbers are higher than with hand scrolling.

## Unreleased SDK builds

To measure an SDK branch before it is released (for example `perf/6.10.0-allfixes` in the SDK repository):

1. `performance/tools/build_local_sdk.sh <Remote_SDK_iOS checkout> ../perf-sdk-builds/vizbee-allfixes-6100` builds the SDK into a local Swift package next to the sample app checkout.
2. Build `performance/vizbee-sdk-local`, which uses that package. To compare it with the other builds in `run.sh`, add it to `variants.conf`.

## Adding a metric

1. Write `measure_<metric>.sh` in `tools/` or `ios/`:
   - The header describes the steps, the checks, the usage and every setting.
   - The builds are taken in turn each round.
   - Each run is checked before it counts: the app is in front, it is the same process, and the TV answered.
   - Results are appended to a CSV.
2. Add it to `run.sh` as a step, and to the tables above.
3. Describe the method in [performance-measurement.md](performance-measurement.md), with any trap found while setting it up.
