# SDK performance: iPad (6th generation) (Model A1893), iOS 17.7.11

Device: iPad (3) (iPad (6th generation) (Model A1893), iPad7,5), iOS 17.7.11

| Build | Git ref | Commit | Packages |
|---|---|---|---|

Values are the statistic over all runs; differences are against no-sdk, with the 95% range in brackets.

| Scenario | Metric | Unit | no-sdk | vizbee-sdk | google-cast-sdk | Runs |
|---|---|---|---|---|---|---|
| Discovery | Memory footprint | MB | 11.7 | 20.67 (+8.97, +8.8 to +9.2) | 15.2 (+3.5, +3.3 to +3.7) | 2 |
| Discovery | Peak memory footprint | MB | 11.9 | 21.5 (+9.6) | 16.1 (+4.2) | 2 |
| Discovery | CPU usage (app) | % | 0.01 | 5.53 (+5.52, +4.82 to +6.06) | 0.33 (+0.32, +0.3 to +0.33) | 2 |
| Discovery | CPU usage (mDNSResponder, system Bonjour service) | % | 0.17 | 0.41 (+0.23, +0.14 to +0.35) | 0.39 (+0.22, +0.11 to +0.32) | 2 |
| Discovery | CPU usage (app + mDNSResponder) | % | 0.18 | 5.93 (+5.75, +5.17 to +6.2) | 0.72 (+0.53, +0.44 to +0.62) | 2 |
| Discovery | Network traffic (total) | KB per min | 71.4 | 951.2 (+879.8, +860.3 to +893.9) | 116.05 (+44.65, +21.1 to +68.2) | 2 |
| Discovery | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 58.1 | 870.07 (+811.97, +756.9 to +852.07) | 62.4 (+4.3, -6.7 to +15.3) | 2 |
| Discovery | Network traffic: SSDP | KB per min | 0 | 72.37 (+72.37, +68.3 to +78.5) | 0 (+0, +0 to +0) | 2 |
| Discovery | Network traffic: mDNS | KB per min | 55.7 | 59.9 (+4.2, -24.23 to +32.63) | 44.35 (-11.35, -33 to +10.3) | 2 |
| Discovery | Network traffic: LAN (HTTP to devices) | KB per min | 2.25 | 737.8 (+735.55, +647.45 to +802.15) | 18.05 (+15.8, +1.3 to +30.3) | 2 |
| Discovery | Network traffic (internet) | KB per min | 13.25 | 69.3 (+56.05, +29.6 to +112.4) | 53.65 (+40.4, +23.8 to +57) | 2 |
| Idle | Memory footprint | MB | 11.6 | 19.73 (+8.13, +7.9 to +8.4) | 15.2 (+3.6, +3.6 to +3.6) | 2 |
| Idle | Peak memory footprint | MB | 11.6 | 20.5 (+8.9) | 15.7 (+4.1) | 2 |
| Idle | CPU usage (app) | % | 0.01 | 0.57 (+0.56, +0.44 to +0.71) | 0.28 (+0.27, +0.22 to +0.32) | 2 |
| Idle | CPU usage (mDNSResponder, system Bonjour service) | % | 0.18 | 0.37 (+0.19, +0.15 to +0.23) | 0.44 (+0.26, +0.22 to +0.3) | 2 |
| Idle | CPU usage (app + mDNSResponder) | % | 0.19 | 0.94 (+0.75, +0.62 to +0.94) | 0.72 (+0.53, +0.44 to +0.62) | 2 |
| Idle | Network traffic (total) | KB per min | 69.2 | 129.8 (+60.6, +46.2 to +68.2) | 279.25 (+210.05, +105.5 to +314.6) | 2 |
| Idle | Network traffic (local network: SSDP, mDNS, DNS, LAN) | KB per min | 46.1 | 100.07 (+53.97, +42.9 to +72) | 212.2 (+166.1, +10.1 to +322.1) | 2 |
| Idle | Network traffic: SSDP | KB per min | 0 | 5.8 (+5.8, +4.6 to +7.3) | 0 (+0, +0 to +0) | 2 |
| Idle | Network traffic: mDNS | KB per min | 43.95 | 50.67 (+6.72, -11.65 to +25.55) | 81.95 (+38, +6.5 to +69.5) | 2 |
| Idle | Network traffic: LAN (HTTP to devices) | KB per min | 1.55 | 43.3 (+41.75, +35.65 to +47.4) | 129.7 (+128.15, +2.9 to +253.4) | 2 |
| Idle | Network traffic (internet) | KB per min | 23.15 | 26.5 (+3.35, -12.2 to +21.8) | 67.05 (+43.9, -15.9 to +103.7) | 2 |
