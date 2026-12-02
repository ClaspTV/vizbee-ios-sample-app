# SDK performance: iPad (6th generation) (Model A1893), iOS 17.7.11

Device: iPad (3) (iPad (6th generation) (Model A1893), iPad7,5), iOS 17.7.11

| Build | Git ref | Commit | Packages |
|---|---|---|---|

Values are the statistic over all runs; differences are against no-sdk, with the 95% range in brackets.

| Scenario | Metric | Unit | no-sdk | vizbee-610 | vizbee-nodiscovery | vizbee-gconly | google-cast-sdk | Runs |
|---|---|---|---|---|---|---|---|---|
| Discovery | Memory footprint | MB | 11.77 | 19.97 (+8.2, +6.9 to +9.13) | 16.77 (+5, +2.73 to +6.43) | 16.9 (+5.13, +2.73 to +6.63) | 14.8 (+3.03, +2.77 to +3.43) | 3 |
| Discovery | Peak memory footprint | MB | 12 | 21.5 (+9.5) | 18.4 (+6.4) | 18.6 (+6.6) | 15.3 (+3.3) | 3 |
| Discovery | CPU usage (app) | % | 0.01 | 3.47 (+3.46, +1.69 to +5.39) | 0.26 (+0.25, +0.11 to +0.41) | 0.26 (+0.25, +0.11 to +0.43) | 0.24 (+0.23, +0.18 to +0.29) | 3 |
| Discovery | CPU usage (mDNSResponder, system Bonjour service) | % | 0.24 | 0.35 (+0.11, +0 to +0.22) | 0.34 (+0.09, -0.03 to +0.21) | 0.25 (+0.01, -0.13 to +0.15) | 0.31 (+0.07, -0.04 to +0.17) | 3 |
| Discovery | CPU usage (app + mDNSResponder) | % | 0.25 | 3.83 (+3.57, +1.91 to +5.43) | 0.6 (+0.35, +0.12 to +0.55) | 0.51 (+0.26, +0.01 to +0.54) | 0.55 (+0.29, +0.17 to +0.42) | 3 |
| Discovery | Network traffic (total) | KB per min | 91.8 | 697.2 (+605.4, -81 to +726) | 174.1 (+82.3, -305.8 to +110.9) | 63.5 (-28.3, -302.1 to +11.6) | 81.9 (-9.9, -280.5 to +82.5) | 3 |
| Discovery | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 34.9 | 528.4 (+493.5, +145.2 to +730.5) | 72.2 (+37.3, +8.1 to +75.3) | 48.17 (+13.27, +0.87 to +30.6) | 57.9 (+23, -13.9 to +49.8) | 3 |
| Discovery | Network traffic: SSDP | KB per min | 0 | 60.53 (+60.53, +46.5 to +68.1) | 0 (+0, +0 to +0) | 0 (+0, +0 to +0) | 0 (+0, +0 to +0) | 3 |
| Discovery | Network traffic: mDNS | KB per min | 33.7 | 45.77 (+12.07, -4.4 to +31.6) | 40.4 (+6.7, -16.53 to +28.23) | 44.27 (+10.57, -4.17 to +31.53) | 41.83 (+8.13, -13.13 to +29.6) | 3 |
| Discovery | Network traffic: LAN (HTTP to devices) | KB per min | 0.93 | 421.8 (+420.87, +86.93 to +667.3) | 29.2 (+28.27, -0.83 to +84.57) | 2.93 (+2, -1.57 to +7.3) | 16.07 (+15.13, -0.67 to +25.6) | 3 |
| Discovery | Network traffic (internet) | KB per min | 59.2 | 55.6 (-3.6, -288.8 to +62.4) | 63.9 (+4.7, -307.8 to +78.5) | 16.4 (-42.8, -303.4 to -12.4) | 58.1 (-1.1, -304.8 to +29.2) | 3 |
| Idle | Memory footprint | MB | 11.77 | 19.17 (+7.4, +6.07 to +8.23) | 16.8 (+5.03, +3.23 to +6.13) | 17.03 (+5.27, +3.23 to +6.4) | 14.7 (+2.93, +2.67 to +3.23) | 3 |
| Idle | Peak memory footprint | MB | 12 | 20.2 (+8.2) | 22.1 (+10.1) | 18.2 (+6.2) | 15.2 (+3.2) | 3 |
| Idle | CPU usage (app) | % | 0.01 | 0.45 (+0.44, +0.25 to +0.64) | 0.54 (+0.53, +0.08 to +1.25) | 0.17 (+0.16, +0.04 to +0.3) | 0.19 (+0.18, +0.12 to +0.25) | 3 |
| Idle | CPU usage (mDNSResponder, system Bonjour service) | % | 0.16 | 0.31 (+0.15, +0.04 to +0.26) | 0.34 (+0.18, +0.07 to +0.27) | 0.31 (+0.15, +0.05 to +0.24) | 0.33 (+0.17, +0.07 to +0.25) | 3 |
| Idle | CPU usage (app + mDNSResponder) | % | 0.17 | 0.76 (+0.59, +0.38 to +0.88) | 0.88 (+0.71, +0.18 to +1.46) | 0.49 (+0.31, +0.13 to +0.53) | 0.52 (+0.35, +0.24 to +0.45) | 3 |
| Idle | Network traffic (total) | KB per min | 260.4 | 104.6 (-155.8, -170.9 to +277.1) | 157.4 (-103, -145.7 to +123.2) | 93.6 (-166.8, -197.2 to +60.9) | 79.8 (-180.6, -184.9 to +36.4) | 3 |
| Idle | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 113.23 | 154.5 (+41.27, -110.63 to +195.47) | 61.37 (-51.87, -198.9 to +24.13) | 42.97 (-70.27, -217.77 to +7.6) | 51.53 (-61.7, -208.43 to +17.23) | 3 |
| Idle | Network traffic: SSDP | KB per min | 0 | 4.33 (+4.33, +3.9 to +4.6) | 0 (+0, +0 to +0) | 0 (+0, +0 to +0) | 0 (+0, +0 to +0) | 3 |
| Idle | Network traffic: mDNS | KB per min | 35.73 | 47.07 (+11.33, -2.6 to +31) | 41.07 (+5.33, -2.77 to +14.67) | 35.67 (-0.07, -9.27 to +10.67) | 49.97 (+14.23, +3.53 to +23.47) | 3 |
| Idle | Network traffic: LAN (HTTP to devices) | KB per min | 77.37 | 102.9 (+25.53, -138.23 to +191.23) | 19.03 (-58.33, -212.2 to +21.57) | 5.8 (-71.57, -225.43 to +11.13) | 1.4 (-75.97, -229.83 to +2.33) | 3 |
| Idle | Network traffic (internet) | KB per min | 5.6 | 18.4 (+12.8, -207.6 to +21.1) | 99.2 (+93.6, -165 to +101.5) | 58.1 (+52.5, -201.2 to +56.3) | 25.2 (+19.6, -196.8 to +33.1) | 3 |
