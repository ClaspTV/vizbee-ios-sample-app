# SDK performance: iPad (6th generation) (Model A1893), iOS 17.7.11

Device: iPad (3) (iPad (6th generation) (Model A1893), iPad7,5), iOS 17.7.11

| Build | Git ref | Commit | Packages |
|---|---|---|---|
| no-sdk | origin/performance/no-sdk | c503ff9a67 | none |
| vizbee-sdk | origin/performance/vizbee-sdk | e5c6a88f8c | google-cast-sdk-m1 4.8.0 vizbee-homeos-sdk 1.0.3 vizbee-homesso-sdk 1.0.3 vizbee-ios-sdk 6.10.0 |
| google-cast-sdk | origin/performance/google-cast-sdk | 6af807de1c | google-cast-sdk-m1 4.8.0 |

Network: device address 192.168.1.246. Devices that answered discovery in the smoke test:

- no-sdk: SSDP 192.168.1.1 TP-Link/TP-Link UPnP/1.1 MiniUPnPd/
- no-sdk: SSDP 192.168.1.145 Linux/2.6 UPnP/1.1 quick_ssdp/1.1
- vizbee-sdk: SSDP 192.168.1.145 Linux/2.6 UPnP/1.1 quick_ssdp/1.1
- vizbee-sdk: Cast BRAVIA-BF1-45e92f25e3181d3ec7d21baa1a85fd1e
- google-cast-sdk: Cast BRAVIA-BF1-45e92f25e3181d3ec7d21baa1a85fd1e

Values are the statistic over all runs; differences are against no-sdk, with the 95% range in brackets.

| Scenario | Metric | Unit | no-sdk | vizbee-sdk | google-cast-sdk | Runs |
|---|---|---|---|---|---|---|
| Launch | Cold launch time (Xcode launch test) | ms | 760.01 | 923.9 (+163.9, +41.97 to +242.3) | 900.65 (+140.64, +86.51 to +198.14) | 30 |
| Launch | Cold launch time, without the first launch of each round | ms | 736.46 | 842.35 (+105.88, +54.38 to +220.28) | 893.02 (+156.56, +109.81 to +195) | 24 |
