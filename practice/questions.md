# Practice independently
Use the schema and collected snapshots. Solutions are in sql/.
1. Find latest renting stations with 0–2 bikes.
2. Count observations, distinct stations and capture times.
3. LEFT JOIN station metadata to latest inventory; classify missing and unavailable stations.
4. Rank stations by historical shortage percentage using DENSE_RANK; compare RANK and ROW_NUMBER.
5. Use CTEs to identify stations at <=20% and >=80% capacity.
6. Calculate hourly shortage rates in Toronto local time for the latest seven days.
7. Use LAG to calculate net inventory changes and elapsed minutes.
8. Identify missing or invalid data and unmatched stations.
9. Calculate overall network KPIs; explain denominator and limitations.
