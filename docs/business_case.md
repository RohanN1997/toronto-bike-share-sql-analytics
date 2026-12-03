# Operational decision support: bicycle availability
## Problem
Customers may reach a station and find no rentable bicycles. Operations teams must decide which stations to inspect first without treating every low-inventory reading as a persistent problem.

## Intended audience
A hypothetical Bike Share operations analyst or redistribution coordinator. This is an independent portfolio case study, not commissioned work.

## Deliverable
A repeatable SQL dispatch-priority report that joins current inventory and station metadata with a rolling seven-day shortage history. The queue puts empty stations first, identifies low stock, and flags insufficient history rather than assigning false confidence.

## KPI definitions
- Shortage observation: a valid renting-station capture with 0–2 rentable vehicles.
- Shortage rate: shortage observations / valid renting observations.
- Recurrence flag: at least 24 valid captures and at least 25% shortage observations over seven days.
- Inventory fill: available vehicles / declared station capacity, where known and positive.
- Net inventory change: difference between consecutive valid captures; not a measure of trips or customer demand.

These thresholds are proposed case-study rules. They are not official service levels. Capture counts are not durations; sampling gaps and irregular cadence affect interpretation.

## Decision workflow
1. Validate input counts, capture time, missing status and station metadata.
2. Inspect the latest dispatch queue (sql/10_dispatch_priority.sql).
3. Review recurrent shortages and time-of-day patterns before planning a shift.
4. Compare potential source stations with destination stations; verify current operational state, proximity, dock availability and truck capacity before moving bikes.
5. Compare shortage observation rates before and after a future intervention, using comparable sampling times and station coverage. No intervention or achieved improvement is claimed.

## Evidence status
SQL and ingestion code are published. Feed accessibility, MySQL execution, measured KPIs and business recommendations based on actual observations still require validation. Do not infer actual station shortages or operational savings from proposed rules.
