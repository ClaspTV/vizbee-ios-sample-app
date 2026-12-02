# SDK Performance Measurement

This page describes how we measure what the Vizbee SDK costs an app at run time: launch time, startup, CPU, memory, energy, network, hangs, frame drops, casting and leaks. The same method applies to iOS, Android, Android TV and Fire TV, so results can be compared across platforms and SDK releases.

The scripts are in this folder. [README.md](README.md) lists every branch and script, and how to run them all or one at a time, on iOS, Android and Fire TV. Each run's summary is kept in `results/<date>-<device>/` (summary files only). Optimisation findings are tracked in the SDK repo's PERFORMANCE-OPTIMIZATION.md.

## Goal

- One command runs everything unattended, and anyone can rerun it on any machine.
- Every platform reports the same metrics in the same CSV format.
- Accuracy first: the same device, the same network and TVs, and the builds measured in turn within each round.
- Results are differences from the app without an SDK, with a 95% range, never raw numbers alone.
- Optimising the SDK is a later, separate step.

## Three builds, three branches

The same sample app (same screens, same videos) is kept on three branches that differ only in the cast SDK. A fourth branch holds the scripts. The table below is for iOS; Android and Fire TV follow the same pattern (see [README.md](README.md) for their branches).

| Branch | Build | Cast integration |
|---|---|---|
| `performance/no-sdk` | Without SDK | None. Baseline. |
| `performance/vizbee-sdk` | Vizbee SDK | Vizbee SDK with its own receiver. |
| `performance/google-cast-sdk` | Google Cast SDK | Google Cast SDK with the Default Media Receiver. |
| `performance/tools` | (scripts) | Runner, measurement scripts, summary, README. |

- Each SDK uses its normal production setup, with no tuning for the test. Where the sample apps differ in something that is not the SDK, it is aligned: on Android both apps use the same Google Cast options (no media notification), because Google Cast rebuilds the notification on every status message from the TV, which made Vizbee's casting CPU look 4× higher than it is.
- The home screen has no thumbnails in any build. Downloading and decoding images cost about 8 points of CPU and hid the SDKs' own cost.
- The runner builds all three as Release builds from the branch heads on origin. The summary records each build's commit and SDK package versions.
- Each branch holds the UI tests the runner drives: a launch test, and a cast session test that connects to the TV, plays a video, stops it and disconnects. In the Without SDK build the cast test walks through the same screens without casting.

## How it is automated

```
performance/run.sh --device <device id> --tv "<TV name>"           # about 3.5 h on iOS
performance/run.sh --device <device id> --tv "<TV name>" --quick   # 1 round of each, to check the setup
```

`--tv` is part of the TV's name as the cast device list shows it. Steps, in order:

1. **build**: check out each branch from origin and build it.
2. **smoke**: launch each build once, and check that it sends discovery probes and that a TV answers. The run stops here if the network or the TVs are wrong.
3. **launch**, **activity**, **hangs**: launch and home-screen measurements.
4. **cast**, **leaks**, **memgraph**: cast sessions with the TV named in `--tv`.
5. **summary**: one table, `summary.md` and `summary.csv`, with each build's value, the difference from Without SDK and its 95% range.

**launch-phases** is not in the default steps. It splits launch time into phases, such as framework loading and SDK setup in `didFinishLaunching`, to show what to optimise. Run it with `--steps launch-phases` when working on launch time. The launch time difference from the **launch** step is the measurement.

Rules that keep runs comparable:

- Within each round the builds run in turn (Without, Vizbee, Google Cast). If the device slows down during the run, all builds are affected equally.
- Builds that vary little from run to run (Without SDK, Google Cast) are measured in odd rounds only in the activity and cast steps. The precision of a difference depends on the build that varies most, which is measured in every round.
- Every recording has a time limit. A stuck recording is stopped and only that run is dropped.
- Every run is checked for TV answers. Runs where no TV answered are listed in the summary.
- The cast test fails, and its run is dropped, if the video does not start playing on the TV.
- The device must be on the same Wi-Fi as the TVs. The TVs stay on with standby off for the whole run. Compare only runs made with the same TVs. The summary records the network and the TVs that answered.
- Recordings, packet captures and logs stay in the results folder next to the summary.

## How each metric is measured

Run counts are per build, per device.

| Step | Metrics | How (iOS) | Runs |
|---|---|---|---|
| launch | Cold launch time | Xcode launch test (`XCTApplicationLaunchMetric`) | 6 rounds of 5 launches |
| launch-phases (optional) | Process start to first frame, and each launch phase, including SDK setup in `didFinishLaunching` | Instruments App Launch | 10 |
| activity | CPU of the app and of the system Bonjour service, memory footprint, network traffic by type (SSDP, mDNS, LAN, internet). Windows: discovery 5–35 s after launch, idle 60–240 s | Instruments Activity Monitor (all processes) and a packet capture of the device's Wi-Fi traffic | 4-min runs: Vizbee 5, others 3 |
| hangs | Hangs over 250 ms, longest hang | Instruments Time Profiler | 3 runs of 60 s |
| cast | CPU, memory, threads, Mach ports and network before connecting, while playing on the TV and after disconnecting; what is not freed (after minus before) | Cast session test with Activity Monitor and a packet capture | Vizbee 3 sessions, others 2 |
| leaks | Memory growth per connect/disconnect cycle, leaked memory | Cast session test, 10 cycles, with Activity Monitor, then with Instruments Leaks | 1 + 1 |
| memgraph | Leaked objects, and which classes and memory regions grew from the first to the last session | Cast session test, 10 cycles, as an Xcode memory performance test that saves a memory graph on the device before and after | 1 |

How the numbers are computed:

- **CPU** in a window is the CPU time used divided by the window's length.
- **Memory, threads and ports** in a window are the median of the samples. Peak memory is the highest sample.
- **Across runs**: mean for CPU and memory. Median for launch, because iOS background work sometimes slows a whole round of launches (on the iPhone 13 one round ran at 540 ms instead of 280 ms, which made the mean show Vizbee faster than no SDK). Median for network, because iOS's own internet traffic sometimes spikes in one run. Maximum for peaks and the longest hang. Total for hang counts.
- **Difference** from Without SDK, with a 95% range from a bootstrap (10,000 resamples).
- **Memory growth per cycle** is the slope of the memory left after each disconnect, over the 10 cycles.

### Why 6 rounds of 5 launches

- The first launch of each round follows a reinstall and is slower: on an iPad 6th gen by 126 ms without an SDK, 199 ms with Vizbee and 63 ms with Google Cast. Launches 2–5 are still cold launches (XCTest ends the app between them) but leave out this one-off cost. With one launch per round every sample would be a first launch.
- Single launches vary by 50–110 ms. With about 30 launches per build the 95% range of a difference is about ±50 ms. With 5 it would be about ±100 ms, too wide to tell the SDKs apart.
- Taking the builds in turn over 6 rounds spreads any drift across all three. Each round costs a reinstall and a test-runner start, so the extra launches within a round are cheap.

## Frame drops while scrolling

Measured on the home list (40 rows), on the home screen and while a video is casting.

**iOS: hitch time ratio, from Instruments.** The list is scrolled by hand while Instruments (Animation Hitches) records the app for 40 s (`ios/record_hitches.sh`). The result is the total hitch time divided by the time the screen was moving, in ms per s, the unit Apple uses (below 5 good, 5–10 warning, above 10 bad). 4 recordings per build and scenario, mean.

- Hand scrolling, not a UI test. During a UI test accessibility stays active, so every row also builds its accessibility information, and the test's scrolling bursts added hitches that varied from run to run. The automated tests (`testScrollHitches`, `testCastingScrollHitches`) stay in the branches for comparing builds within one run.
- Instruments keeps only part of a 40 s recording (about 20–30 s of frames). Only the frames it kept are counted, from the first to the last presented frame.
- Moving time is the sum of the gaps between presented frames that are 100 ms or shorter.
- To find the cause, record with Time Profiler as well (`record_hitches.sh … profile`) and map the main thread's samples to the hitch windows (`ios/profile_hitches.py`). If the main thread is mostly idle during the hitches, they come from the render server or GPU, not from the app or the SDK. On the iPad 6th gen the main thread was busy for less than 16 ms in 40 of 45 hitches.

**Android: janky frames, from `dumpsys gfxinfo`.** The frame statistics are reset, then the list is scrolled with `adb input swipe`: 3 flings down and 3 back up, 5 times (about 76 s). gfxinfo reports the frames drawn and the janky frames (frames that missed their deadline), with frame time percentiles. 3 rounds per build, builds taken in turn (`android/measure_jank.sh`). For reference, Android vitals counts an app as slow when more than 50% of frames take over 16 ms, and frozen when more than 0.1% take over 700 ms.

**Positive control (Android).** A no-SDK build that blocks the main thread for 100 ms every 0.5 s while the list scrolls (`android/jank-positive-control.patch`). The method passes if it counts about one frame of 100 ms or more per freeze the app logs. On the Nexus 6: 63 freezes logged, 63 frames of 93 ms or slower.

## Results format

Every platform writes the same `summary.csv`, one row per metric:

```csv
Device,Scenario,Metric,Unit,no-sdk,vizbee-sdk,vizbee-sdk difference,vizbee-sdk difference %,vizbee-sdk difference 95% range,google-cast-sdk,google-cast-sdk difference,google-cast-sdk difference %,google-cast-sdk difference 95% range,Runs,Statistic,Tool,Notes
"iPad (6th generation), iOS 17.7.11",Launch,Cold launch time (Xcode launch test),ms,826.91,992.41,+165.5,+20.0%,+59.59 to +207.75,1013.55,+186.64,+22.6%,+89.08 to +226.81,20,median,XCTest: XCTApplicationLaunchMetric,"Every measured launch, rounds of 5 taken in turn across builds"
```

- Scenario and metric names, units and windows are the same on every platform. A metric a platform cannot measure is left out, not filled with a substitute.
- The summary header records the device, the OS version, the build commits, the SDK versions, the network and the TVs that answered.

## Android and Fire TV

Same builds, same rounds and the same rule of taking builds in turn; only the tools change. Everything is driven over `adb` and works on any Android version (the Nexus 6 runs Android 7, which has no Perfetto).

| Metric | iOS tool | Android and Fire TV tool |
|---|---|---|
| CPU | Activity Monitor | CPU time from `/proc/<pid>/stat` (all threads, including ended ones) over the window, plus Google Play services' CPU, because Google Cast discovery runs there |
| Main thread | Time Profiler | The main thread's CPU time from `/proc/<pid>/task/<pid>/stat` |
| Memory | Activity Monitor footprint | `dumpsys meminfo` TOTAL PSS, median of 3 samples 10 s apart, read after the CPU window |
| Energy | Power Profiler (iOS 26) | `dumpsys batterystats` estimated power use for the app and Play services, with the phone marked unplugged |
| Cast sessions | XCUITest | UI Automator test with the same steps; it reports each step as an instrumentation status |
| Leaks | Leaks, memory graph | View, Activity and AppContext counts after each session, and a heap dump after the last |
| Frame drops | Animation Hitches | `dumpsys gfxinfo` janky frames |

On Fire TV the SDK is the receiver: the scenarios are idle, playing (video started on the TV), connected (phone connected) and casting (cast from an iPhone running `CastSessionTests`).

## Traps that silently break a run

Each of these produced wrong numbers at least once before it was caught.

**iOS**

- Uninstalling the app resets its Local Network permission. The prompt then stays on screen and the SDK can't discover. Install builds over each other instead.
- Two Instruments recordings at once fail ("could not lock kperf") and save no frames. Wait for each export to finish before the next recording.
- `xctrace export --toc` can crash on Time Profiler traces; export the table by schema instead.
- The cast bar is added by the app in code, not from the cloud config. Remove it in code in every build.

**Android**

- A build without an SDK may have no INTERNET permission (the SDKs' libraries normally add it). It then loads no images and looks far lighter than it is. Check that every build declares it.
- `dumpsys meminfo` makes the app do work. Never run it inside a CPU window.
- Android updates each app's CPU total in batterystats only now and then, so an energy window can include CPU from before it. Check it against the `/proc` CPU of the same window.
- The Vizbee SDK's `RemoteActivity` is transparent and can stay in front after its card closes. UI Automator then can't see the app under it, so the tests press Back until the app's own screen is visible.
- A partial player card configuration (without `firstPlayerCard`) crashes the SDK. Pass the complete configuration when suppressing the player card.
- An instrumentation test holds the UI Automation connection, so `uiautomator dump` fails while it runs and a stale dump file can be read. The scripts delete the dump before each read.
- The cloud config decides whether the SDK opens cards at startup (cast introduction, for example). Check the config the SDK downloads before measuring.
- Play Protect may ask about the test builds. `run_android.sh` can tap the dialog away (`PLAY_PROTECT_TAP`).
- Don't touch the phone during a run.

**Fire TV**

- After an app is installed, Fire OS links its DIAL name only after a reboot; until then the phone never connects.
- The stick sleeps after 5 minutes without remote input. Use `svc power stayon true`, and restore it afterwards.
- With several profiles, "Who's watching?" appears after boot or wake, and the first key press after boot is ignored.
- With `set -o pipefail`, `adb shell dumpsys … | grep -m 1` fails on a broken pipe; grep on the device instead.

## Open items

- Launch time, hangs and the packet capture are iOS only so far. On Android, startup is measured as CPU and memory in the first 30 s.
- A full packet capture on Android needs a rooted or test device. Without one, report network totals only.
- iOS frame drops are measured by hand. An automated version would need a way to scroll without a UI test, for example a scroll driven from inside the app.
