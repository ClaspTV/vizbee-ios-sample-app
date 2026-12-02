# SDK performance measurement: how to run it

This folder holds the scripts that measure what a cast SDK costs an app on a real device, on iOS, Android and Fire TV. The method, the metrics and why they are measured this way are in [SDK Performance Measurement](performance-measurement.md). This page covers setting up and running the scripts, either all together or one metric at a time.

All the measurements compare builds of the same sample app that differ only in the SDK they contain. Each build lives on its own branch:

| Platform | Repository | Branch | Build |
|---|---|---|---|
| iOS | `ClaspTV/vizbee-ios-sample-app` | `performance/no-sdk` | No SDK (the baseline) |
| | | `performance/google-cast-sdk` | Google Cast SDK only |
| | | `performance/vizbee-sdk` | Vizbee SDK, released version (Swift Package Manager) |
| | | `performance/vizbee-sdk-local` | Vizbee SDK built locally from an SDK branch (see [Unreleased SDK builds](#unreleased-sdk-builds)) |
| | | `performance/tools` | These scripts and the results summaries |
| Android | `ClaspTV/vizbee-android-sample-app` | `performance/measurement-wo-vizbee-on-homesso` | No SDK |
| | | `performance/measurement-just-chromecast` | Google Cast SDK only |
| | | `performance/measurement-on-homesso` | Vizbee SDK with Google Cast |
| | | `performance/measurement-vizbee-no-googlecast` | Vizbee SDK with Google Cast removed (SDK build `6.9.16-nogc`) |
| Fire TV | `ClaspTV/vizbee-ftv-atv-demo-app` | `performance/no-sdk`, `performance/vizbee-sdk` | Receiver app without and with the Vizbee SDK |

All the phone builds share the same screens: a home list of 40 videos without thumbnails (image loading would hide the SDK's cost), no cast bar, and SDK logging off. Each branch also holds the UI tests the scripts drive.

## What there is to run

| Metric | iOS | Android | Fire TV |
|---|---|---|---|
| Cold launch time | `run.sh --steps launch` | | |
| Startup: CPU and memory in the first 30 s | `tools/measure_startup_first30.sh` | `android/run_android.sh … startup` | |
| Idle on the home screen: CPU, memory, energy | `run.sh --steps activity` | `android/run_android.sh … idle` | `firetv/measure_firetv.sh` |
| Discovery: CPU, network | `run.sh --steps activity` | `android/measure_android.sh` | |
| Hangs over 250 ms | `run.sh --steps hangs` | | |
| Casting: CPU, memory, energy | `run.sh --steps cast` | `android/run_android.sh … casting` | `firetv/measure_firetv.sh` |
| Memory over repeated cast sessions, leaks | `run.sh --steps leaks,memgraph` | `android/run_android.sh … sessions` | `SESSIONS=10 firetv/measure_firetv.sh` |
| Frame drops while scrolling | `ios/record_hitches.sh` (scrolling by hand) | `android/run_android.sh … jank` | |
| Energy | `run.sh --steps energy` (iOS 26 devices) | `android/measure_energy.sh` | |

## iOS

### Requirements

- A Mac with Xcode (tested with Xcode 26.3), signed in to an Apple developer team that can sign the sample app.
- `tcpdump` access to `/dev/bpf*` without sudo: install Wireshark's ChmodBPF (it adds you to the `access_bpf` group), then log out and back in.
- The device connected by USB, trusted, with Developer Mode on, Auto-Lock set to Never, unlocked, and on the same Wi-Fi network as the TVs.
- The TVs switched on for the whole run, with automatic standby off. Discovery costs depend on the TVs that answer, so use the same TVs when comparing runs.
- Local Network access allowed for the sample app. All builds share one bundle ID, so allowing it once is enough, as long as builds are installed over each other. Uninstalling the app resets the permission, and the prompt then sits on screen during the measurement.

`xcrun devicectl list devices` lists the devicectl id (the `Identifier` column); the UDID is in Xcode's Devices window.

### All steps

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

### Startup, first 30 s

Builds come from `run.sh --steps build` (`results/<run>/build/<label>/Build/Products/Release-iphoneos/VizbeeDemo.app`):

```bash
performance/tools/measure_startup_first30.sh <device udid> <devicectl id> <output dir> 3 \
    no-sdk=<path>/VizbeeDemo.app google-cast-sdk=<path>/VizbeeDemo.app vizbee-sdk=<path>/VizbeeDemo.app
```

It appends one line per launch to `startup.csv`: the app's CPU over the first 30 s (launch work included), memory 25–35 s after launch, and mDNSResponder's CPU.

### Frame drops (hitches) while scrolling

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

## Android

### Requirements

- JDK 17 for the sample app (Android Studio's: `export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`).
- The phone connected over USB with USB debugging on, and the screen kept on while charging (Developer options > Stay awake). It must be on the same Wi-Fi as the TVs and signed in to Google Play services.
- `ANDROID_SERIAL` set to the phone's serial (`adb devices`), and `CAST_TV` set to the TV's name as the cast list shows it.

### Building the APKs

From each sample app branch in the table above:

```bash
./gradlew app:assembleBenchmark app:assembleDebugAndroidTest
cp app/build/outputs/apk/benchmark/app-benchmark.apk <apk dir>/<build>.apk
cp app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk <apk dir>/<build>-test.apk
```

Name them `no-sdk.apk`, `google-cast.apk` and `google-cast-test.apk`, `vizbee.apk` and `vizbee-test.apk`. The Vizbee branch uses the released SDK (6.9.16). To build it with an unreleased SDK, publish the SDK to the local Maven repository and pass its version: `./gradlew -PvizbeeSdkVersion=6.9.16-allfixes app:assembleBenchmark …`.

For the jank positive control, apply `android/jank-positive-control.patch` to the no-SDK branch, build it as `no-sdk-stall.apk`, then revert the patch.

### All steps

```bash
cd performance/android
ANDROID_SERIAL=<serial> CAST_TV="<TV name>" ./run_android.sh <apk dir> <output dir>          # startup, idle, casting, sessions, jank: about 3 hours
ANDROID_SERIAL=<serial> CAST_TV="<TV name>" ./run_android.sh <apk dir> <output dir> jank     # one step
ANDROID_SERIAL=<serial> ./run_android.sh <apk dir> <output dir> jank-control                 # the jank positive control
```

| Step | Script and settings | What it writes |
|---|---|---|
| startup | `measure_startup.sh`, `FROM_LAUNCH=1 WINDOW=30`, 3 rounds | `startup/startup.csv`: CPU from launch to 30 s, Play services CPU, memory |
| idle | `measure_startup.sh`, `SETTLE=45 WINDOW=180`, 3 rounds | `idle/startup.csv`: CPU, energy and memory 45–225 s after launch |
| casting | `measure_casting.sh`, `CLOSE_CARD=1 SETTLE=5 WINDOW=180`, 3 rounds | `casting/casting.csv`: CPU, energy and memory over 3 minutes of casting |
| sessions | `measure_sessions.sh`, 10 sessions | `sessions/sessions.csv`: memory and View counts after each session, and a heap dump |
| jank | `measure_jank.sh`, `ITERATIONS=5`, 3 rounds | `jank/jank.csv`: frames, janky frames and percentiles, on the home screen and while casting |
| jank-control | `measure_jank.sh` on `no-sdk-stall.apk` | The number of freezes logged and the number of frames of 100 ms or more, which should match |

Each script's header describes its steps, its checks and all its settings. The other scripts in `android/` are:
- `measure_android.sh`: idle, discovery and casting in one pass.
- `measure_energy.sh`: energy per scenario.
- `measure_growth.sh`: memory growth while idle and over repeated discovery.

Don't touch the phone while a step runs. A tap can take the app out of its scenario: the run is then dropped or, worse, measured on the wrong screen.

## Fire TV

```bash
performance/firetv/measure_firetv.sh <tv adb serial> <iphone udid> <iphone .xctestrun> "<tv name>" <output dir> 3 \
    no-sdk=<path>/no-sdk.apk vizbee-sdk=<path>/vizbee-sdk.apk
/usr/bin/python3 performance/firetv/firetv_summary.py <output dir>
```

The iPhone runs the iOS sample app's `CastSessionTests` to cast to the TV. The scenarios are idle, playing (video started on the TV), connected and casting. Set `SCENARIOS` for a subset, and `SESSIONS=10` for memory over repeated sessions. The device traps are listed in [performance-measurement.md](performance-measurement.md#traps-that-silently-break-a-run).

## Unreleased SDK builds

To measure an SDK branch before it is released:

- **iOS:** `performance/tools/build_local_sdk.sh <Remote_SDK_iOS checkout> ../perf-sdk-builds/vizbee-allfixes-6100` builds the SDK into a local Swift package next to the sample app checkout. Then build `performance/vizbee-sdk-local`, which uses that package.
- **Android:** in the SDK repository, run `./gradlew :sender-sdk:publishToMavenLocal -PdeploySenderSdk -PPUBLISH_VERSION=<version>`. If the branch changes the `utils` or `sync` modules, publish those first with the versions named in `gradle/versions.gradle`. Then build the sample app with `-PvizbeeSdkVersion=<version>`.

## Adding a metric

1. Write `measure_<metric>.sh` in the platform folder:
   - The header describes the steps, the checks, the usage and every setting.
   - The builds are taken in turn each round.
   - Each run is checked before it counts: the app is in front, it is the same process, and the TV answered.
   - Results are appended to a CSV.
2. Add it to `run.sh` (iOS) or `run_android.sh` (Android) as a step.
3. Describe the method in [performance-measurement.md](performance-measurement.md), with any trap found while setting it up.
