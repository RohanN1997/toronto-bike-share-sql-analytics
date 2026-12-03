# Toronto Bike Share | Inventory Optimization & Operational Analytics

**Independent portfolio case study · MySQL 8 · Python · Public GBFS data**

## Executive summary
A decision-support system designed to help a hypothetical bike-share operations team identify empty and low-stock stations, distinguish recurring shortages from isolated readings, and prioritize replenishment investigations. This project is not affiliated with Bike Share Toronto.

## Business problem
An empty station can prevent a customer from starting a trip. A network-wide average alone cannot tell an operations coordinator which stations require immediate attention. This project combines current inventory, historical observations and station metadata into a station-level priority queue.

## Analytics architecture

```mermaid
flowchart LR
 A[Public GBFS feed] --> B[Python collector]
 B --> C[MySQL station and snapshot tables]
 C --> D[Data quality checks]
 D --> E[Inventory and historical KPIs]
 E --> F[Dispatch priority report]
```

## Business deliverables

| Decision | SQL deliverable |
|---|---|
| Which stations are currently empty or low? | [Current availability](sql/01_low_availability.sql) |
| What is the coverage of collected data? | [Network coverage](sql/02_network_kpis.sql) |
| Which stations require investigation? | [Station inventory](sql/03_station_inventory.sql) |
| Which stations have recurring shortages? | [Shortage ranking](sql/04_shortage_ranking.sql) |
| Where might redistribution be considered? | [Inventory fill](sql/05_redistribution.sql) |
| When are shortages observed most frequently? | [Hourly analysis](sql/06_hourly_shortages.sql) |
| Where is available inventory changing? | [Inventory changes](sql/07_inventory_changes.sql) |
| Are the observations reliable? | [Quality checks](sql/08_data_quality.sql) |
| What are the network-wide KPIs? | [Final KPIs](sql/09_final_kpis.sql) |
| What should the coordinator inspect first? | [Dispatch priority queue](sql/10_dispatch_priority.sql) |

| How do ranking functions handle tied shortage rates? | [Ranking comparison](sql/11_ranking_comparison.sql) |
| Which stations show rapid inventory declines? | [Inventory decline alerts](sql/12_inventory_declines.sql) |
| Which stations meet the recurrence threshold? | [Recurring shortages](sql/13_recurring_shortages.sql) |

## Decision rules
- P1: currently renting and zero available vehicles.
- P2: currently renting and one or two available vehicles.
- Recurring shortage: at least 24 valid observations and a shortage rate of at least 25% within the latest seven-day window.
- Insufficient history is explicitly flagged. These are proposed analytical thresholds, not official operating standards.

## Data and reproducibility
Source: [City of Toronto Bike Share open data](https://open.toronto.ca/dataset/bike-share-toronto/). The Python collector discovers station feeds from a configurable GBFS discovery URL. Repeated captures are required for historical analysis. See [setup](SETUP.md) and [business case](docs/business_case.md).

## Evidence and limitations
The repository contains 14 SQL scripts (one schema and thirteen analytical scripts) and a Python ingestion implementation. Live ingestion and MySQL execution are not yet validated; no measured shortage rates, savings or achieved service improvements are claimed. [Results report template](results/report_template.md) specifies the evidence to capture. Availability changes are not equivalent to trip demand, and irregular sampling can bias shortage rates. Redistribution decisions also require operational constraints and current conditions.

## Reproducible validation
A [synthetic acceptance fixture](tests/fixture.sql) contains 96 status observations and 5 station metadata records. The [expected-results report](results/fixture_report.md) documents 72 valid renting observations and a 27.78% shortage rate for this test dataset only. Run [the MySQL acceptance check](tests/check_results.py) after loading the schema and fixture into a disposable database. These are expected values, not live Toronto findings or confirmed MySQL execution.

Supplementary learning exercises are kept separately in [practice](practice/questions.md).
