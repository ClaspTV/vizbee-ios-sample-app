# SDK performance: iPad (6th generation) (Model A1893), iOS 17.7.11

Device: iPad (3) (iPad (6th generation) (Model A1893), iPad7,5), iOS 17.7.11

| Build | Git ref | Commit | Packages |
|---|---|---|---|
| no-sdk | origin/performance/no-sdk | cd395c9c9e | none |
| vizbee-sdk | origin/performance/vizbee-sdk | ecdbdfd404 | google-cast-sdk-m1 4.8.0 vizbee-homeos-sdk 1.0.3 vizbee-homesso-sdk 1.0.3 vizbee-ios-sdk 6.10.0 |
| google-cast-sdk | origin/performance/google-cast-sdk | fef67f3fbe | google-cast-sdk-m1 4.8.0 |

Values are the statistic over all runs; differences are against no-sdk, with the 95% range in brackets.

| Scenario | Metric | Unit | no-sdk | vizbee-sdk | google-cast-sdk | Runs |
|---|---|---|---|---|---|---|
| Launch | Cold launch time (Xcode launch test) | ms | 685.42 | 799.04 (+113.61, +25.4 to +202.7) | 824.23 (+138.81, +51.97 to +226.63) | 5 |
| Launch | Cold launch time, without the first launch of each round | ms | 658.45 | 769.28 (+110.83, +48.76 to +187.63) | 804.18 (+145.73, +75.1 to +235.31) | 4 |
| Launch | Process start to first frame | ms | 601.5 | 739.5 (+138) | 884.9 (+283.4) | 1 |
| Launch phase | Process creation | ms | 339.7 | 358 (+18.3) | 341.5 (+1.8) | 1 |
| Launch phase | System interface initialization | ms | 14.8 | 30.2 (+15.4) | 58.7 (+43.9) | 1 |
| Launch phase | Static runtime initialization (frameworks and static initializers) | ms | 5.2 | 21.2 (+16) | 18.7 (+13.5) | 1 |
| Launch phase | UIKit initialization | ms | 44.2 | 37.4 (-6.8) | 39.1 (-5.1) | 1 |
| Launch phase | UIKit scene creation | ms | 2.2 | 2.4 (+0.2) | 1.6 (-0.6) | 1 |
| Launch phase | didFinishLaunchingWithOptions (SDK setup) | ms | 20 | 124 (+104) | 252.1 (+232.1) | 1 |
| Launch phase | Initial frame rendering | ms | 175.5 | 166.4 (-9.1) | 173.2 (-2.3) | 1 |
| Discovery | Memory footprint | MB | 11.7 | 20.6 (+8.9) | 15.2 (+3.5) | 1 |
| Discovery | Peak memory footprint | MB | 11.8 | 20.6 (+8.8) | 15.4 (+3.6) | 1 |
| Discovery | CPU usage (app) | % | 0.01 | 6.56 (+6.55) | 0.3 (+0.29) | 1 |
| Discovery | CPU usage (mDNSResponder, system Bonjour service) | % | 0.07 | 0.21 (+0.14) | 0.31 (+0.24) | 1 |
| Discovery | CPU usage (app + mDNSResponder) | % | 0.08 | 6.77 (+6.69) | 0.61 (+0.53) | 1 |
| Discovery | Network traffic (total) | KB per min | 34 | 1078.2 (+1044.2) | 147.7 (+113.7) | 1 |
| Discovery | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 33.9 | 1061.6 (+1027.7) | 94.8 (+60.9) | 1 |
| Discovery | Network traffic: SSDP | KB per min | 0 | 105.8 (+105.8) | 0 (+0) | 1 |
| Discovery | Network traffic: mDNS | KB per min | 33.9 | 53.3 (+19.4) | 68.7 (+34.8) | 1 |
| Discovery | Network traffic: LAN (HTTP to devices) | KB per min | 0 | 902.5 (+902.5) | 26.1 (+26.1) | 1 |
| Discovery | Network traffic (internet) | KB per min | 0.1 | 16.7 (+16.6) | 53 (+52.9) | 1 |
| Idle | Memory footprint | MB | 11.6 | 19.8 (+8.2) | 15.1 (+3.5) | 1 |
| Idle | Peak memory footprint | MB | 11.6 | 19.8 (+8.2) | 15.2 (+3.6) | 1 |
| Idle | CPU usage (app) | % | 0.03 | 0.66 (+0.63) | 0.73 (+0.7) | 1 |
| Idle | CPU usage (mDNSResponder, system Bonjour service) | % | 0.1 | 0.4 (+0.3) | 0.76 (+0.66) | 1 |
| Idle | CPU usage (app + mDNSResponder) | % | 0.13 | 1.06 (+0.93) | 1.49 (+1.36) | 1 |
| Idle | Network traffic (total) | KB per min | 30.9 | 101.1 (+70.2) | 235.6 (+204.7) | 1 |
| Idle | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 26.6 | 93.5 (+66.9) | 85.9 (+59.3) | 1 |
| Idle | Network traffic: SSDP | KB per min | 0 | 17.4 (+17.4) | 0 (+0) | 1 |
| Idle | Network traffic: mDNS | KB per min | 26.6 | 74.4 (+47.8) | 85.9 (+59.3) | 1 |
| Idle | Network traffic: LAN (HTTP to devices) | KB per min | 0 | 1.7 (+1.7) | 0 (+0) | 1 |
| Idle | Network traffic (internet) | KB per min | 4.3 | 7.6 (+3.3) | 149.7 (+145.4) | 1 |
| Launch + Discovery | Hangs over 250 ms in the first 35 s | count | 0 | 0 (+0) | 0 (+0) | 1 |
| Launch + Discovery | Hangs after 35 s | count | 0 | 0 (+0) | 0 (+0) | 1 |
| Launch + Discovery | Longest hang | ms | 0 | 0 (+0) | 0 (+0) | 1 |
