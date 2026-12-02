# SDK performance: iPad (6th generation) (Model A1893), iOS 17.7.11

Device: iPad (3) (iPad (6th generation) (Model A1893), iPad7,5), iOS 17.7.11

| Build | Git ref | Commit | Packages |
|---|---|---|---|
| no-sdk | origin/performance/no-sdk | cd395c9c9e | none |
| vizbee-sdk | origin/performance/vizbee-sdk | ecdbdfd404 | google-cast-sdk-m1 4.8.0 vizbee-homeos-sdk 1.0.3 vizbee-homesso-sdk 1.0.3 vizbee-ios-sdk 6.10.0 |
| google-cast-sdk | origin/performance/google-cast-sdk | fef67f3fbe | google-cast-sdk-m1 4.8.0 |

Network: device address 192.168.1.241. Devices that answered discovery in the smoke test:

- vizbee-sdk: SSDP 192.168.1.145 Linux/2.6 UPnP/1.1 quick_ssdp/1.1
- vizbee-sdk: Cast BRAVIA-BF1-45e92f25e3181d3ec7d21baa1a85fd1e
- google-cast-sdk: Cast BRAVIA-BF1-45e92f25e3181d3ec7d21baa1a85fd1e

Values are the statistic over all runs; differences are against no-sdk, with the 95% range in brackets.

| Scenario | Metric | Unit | no-sdk | vizbee-sdk | google-cast-sdk | Runs |
|---|---|---|---|---|---|---|
| Launch | Cold launch time (Xcode launch test) | ms | 839.49 | 994.44 (+154.94, +98.51 to +224.93) | 990.58 (+151.08, +99.71 to +211.85) | 30 |
| Launch | Cold launch time, without the first launch of each round | ms | 812.65 | 946.07 (+133.42, +100.58 to +166.64) | 965.51 (+152.86, +104.36 to +220.93) | 24 |
| Launch | Process start to first frame | ms | 635.37 | 772.38 (+137.01, +116.13 to +157.83) | 912.55 (+277.18, +256.12 to +299.24) | 10 |
| Launch phase | Process creation | ms | 359.7 | 372.24 (+12.54, -6.74 to +31.64) | 359.83 (+0.13, -18.1 to +17.93) | 10 |
| Launch phase | System interface initialization | ms | 15.48 | 34.86 (+19.38, +15.66 to +23.05) | 25.27 (+9.79, +6.62 to +13.02) | 10 |
| Launch phase | Static runtime initialization (frameworks and static initializers) | ms | 6.58 | 27.74 (+21.16, +16.55 to +26.23) | 17.75 (+11.17, +9.46 to +12.86) | 10 |
| Launch phase | UIKit initialization | ms | 50.89 | 51.83 (+0.94, -6.38 to +7.83) | 43.88 (-7.01, -12.27 to -2.79) | 10 |
| Launch phase | UIKit scene creation | ms | 2.84 | 3.03 (+0.19, -1.77 to +2.83) | 2.15 (-0.69, -1.84 to +0.25) | 10 |
| Launch phase | didFinishLaunchingWithOptions (SDK setup) | ms | 27.57 | 119.49 (+91.92, +84.88 to +98.08) | 247.06 (+219.49, +213.55 to +228.79) | 10 |
| Launch phase | Initial frame rendering | ms | 172.28 | 163.23 (-9.05, -15.9 to -2.06) | 216.57 (+44.29, +34.39 to +55.98) | 10 |
| Discovery | Memory footprint | MB | 11.76 | 16.6 (+4.84, +4.76 to +4.94) | 14.56 (+2.8, +2.72 to +2.9) | 5 |
| Discovery | Peak memory footprint | MB | 11.9 | 16.9 (+5) | 14.7 (+2.8) | 5 |
| Discovery | CPU usage (app) | % | 0.01 | 0.28 (+0.27, +0.22 to +0.3) | 0.04 (+0.03, +0.02 to +0.03) | 5 |
| Discovery | CPU usage (mDNSResponder, system Bonjour service) | % | 0.01 | 0.1 (+0.08, +0.06 to +0.1) | 0.1 (+0.09, +0.06 to +0.12) | 5 |
| Discovery | CPU usage (app + mDNSResponder) | % | 0.02 | 0.38 (+0.36, +0.28 to +0.4) | 0.14 (+0.11, +0.09 to +0.14) | 5 |
| Discovery | Network traffic (total) | KB per min | 11.4 | 41 (+29.6, +10.3 to +89.1) | 21.6 (+10.2, -9.1 to +16.6) | 5 |
| Discovery | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 1.62 | 28.04 (+26.42, +25.58 to +27.48) | 11.2 (+9.58, +5.92 to +13.06) | 5 |
| Discovery | Network traffic: SSDP | KB per min | 0 | 18.9 (+18.9, +18.9 to +18.9) | 0 (+0, +0 to +0) | 5 |
| Discovery | Network traffic: mDNS | KB per min | 0 | 4.8 (+4.8, +4.8 to +4.8) | 9.68 (+9.68, +5.84 to +13.24) | 5 |
| Discovery | Network traffic: LAN (HTTP to devices) | KB per min | 1.48 | 3.88 (+2.4, +2.16 to +2.64) | 1.52 (+0.04, -0.16 to +0.3) | 5 |
| Discovery | Network traffic (internet) | KB per min | 9.9 | 13.8 (+3.9, -15.4 to +60.6) | 6 (-3.9, -23.2 to +3.9) | 5 |
| Idle | Memory footprint | MB | 11.68 | 16.26 (+4.58, +4.5 to +4.68) | 14.48 (+2.8, +2.7 to +2.92) | 5 |
| Idle | Peak memory footprint | MB | 11.8 | 16.5 (+4.7) | 14.7 (+2.9) | 5 |
| Idle | CPU usage (app) | % | 0.01 | 0.07 (+0.06, +0.06 to +0.07) | 0.04 (+0.03, +0.02 to +0.03) | 5 |
| Idle | CPU usage (mDNSResponder, system Bonjour service) | % | 0.02 | 0.08 (+0.07, +0.05 to +0.09) | 0.1 (+0.09, +0.06 to +0.11) | 5 |
| Idle | CPU usage (app + mDNSResponder) | % | 0.03 | 0.16 (+0.13, +0.1 to +0.15) | 0.14 (+0.11, +0.09 to +0.14) | 5 |
| Idle | Network traffic (total) | KB per min | 7.3 | 15.2 (+7.9, -1.4 to +17.2) | 26.5 (+19.2, +6.8 to +76.2) | 5 |
| Idle | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 4.4 | 9.74 (+5.34, +2.9 to +7.4) | 10.46 (+6.06, +3.24 to +8.92) | 5 |
| Idle | Network traffic: SSDP | KB per min | 0 | 0.7 (+0.7, +0.7 to +0.7) | 0 (+0, +0 to +0) | 5 |
| Idle | Network traffic: mDNS | KB per min | 2.98 | 7.36 (+4.38, +2.02 to +6.42) | 8.28 (+5.3, +2.54 to +8) | 5 |
| Idle | Network traffic: LAN (HTTP to devices) | KB per min | 1.32 | 1.5 (+0.18, +0.08 to +0.3) | 1.44 (+0.12, +0.02 to +0.22) | 5 |
| Idle | Network traffic (internet) | KB per min | 3.6 | 3.9 (+0.3, -3.9 to +10) | 17.5 (+13.9, -0.1 to +70.8) | 5 |
| Launch + Discovery | Hangs over 250 ms in the first 35 s | count | 0 | 0 (+0) | 0 (+0) | 1 |
| Launch + Discovery | Hangs after 35 s | count | 0 | 0 (+0) | 0 (+0) | 1 |
| Launch + Discovery | Longest hang | ms | 0 | 0 (+0) | 0 (+0) | 1 |
