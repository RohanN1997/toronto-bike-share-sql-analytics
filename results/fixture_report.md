# Synthetic acceptance-test report (not Toronto live observations)
The fixture deliberately contains 5 station metadata rows, 4 stations reporting status, and 24 hourly captures: 96 station-status rows. 24 rows belong to a non-renting station and are excluded from availability KPIs.

| Metric | Expected value |
|---|---:|
| Valid renting observations | 72 |
| Distinct valid renting stations | 3 |
| Distinct capture times | 24 |
| Shortage observations | 20 |
| Shortage observation rate | 27.78% |
| Average available vehicles | 8.71 |
| Latest priority stations | 2 |
| Recurring shortage stations | 2 |

Expected dispatch order: DEMO_A (0 bikes; 13/24 shortages, 54.17%), then DEMO_B (2 bikes; 7/24 shortages, 29.17%). DEMO_C has no shortages. DEMO_D is not renting; DEMO_E has no status. This tests the exclusion rules and the recurrence threshold. The 24 observations are a single day, not seven days of coverage; seven-day analysis is a lookback window.

Expected results are calculated from the fixture; MySQL execution must pass the acceptance check before describing these as verified execution outputs. No results are claimed for the real Toronto network.
