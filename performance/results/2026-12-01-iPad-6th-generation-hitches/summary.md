# Frame drops while scrolling, iPad 6th generation (iOS 17.7)

`ios/record_hitches.sh`, home list scrolled by hand, 4 recordings of 40 s per build and scenario. Hitch time ratio in ms of hitch per s of scrolling (Apple: below 5 good, 5–10 warning, above 10 bad). Casting: video playing on a Google TV Streamer.

| Scenario | Build | Per recording (ms/s) | Mean |
|---|---|---|---|
| Home screen | No SDK | 16.3, 22.6, 21.6, 19.7 | 20.1 |
| Home screen | Google Cast | 23.9, 15.8, 20.4, 23.0 | 20.8 |
| Home screen | Vizbee 6.10.0 with fixes | 23.1, 17.3, 16.1, 26.5 | 20.8 |
| Casting | Google Cast | 28.0, 27.0, 25.9, 18.4 | 24.8 |
| Casting | Vizbee 6.10.0 with fixes | 34.7, 24.8, 10.8, 15.4 | 21.4 |

- All builds, including the one without an SDK, are in the same range, so the hitches come from the app's list on this iPad, not from an SDK. The 34.7 recording has one burst at 15–16.5 s.
- Time Profiler: the app's main thread was busy for less than 16 ms in 40 of 45 hitches, so the hitches come from the render server and GPU. About 12% of the main thread's time was the recording's own logging overhead.
- Removing the rows' rounded corners made no difference (17.0 and 23.9 ms/s without, 21.3 and 20.0 with).
- Builds: sample app branches `performance/no-sdk`, `performance/google-cast-sdk` and `performance/vizbee-sdk-local` (SDK branch `perf/ios-6.10.0-allfixes`).
