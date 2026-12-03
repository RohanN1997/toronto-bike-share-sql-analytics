-- Seven-day recurrence threshold: 24 valid observations and >=25% low-stock observations.
WITH latest AS (SELECT MAX(captured_at_utc) AS ts FROM station_snapshots),
 recurring AS (
 SELECT x.station_id,COUNT(*) AS valid_captures,
 SUM(x.bikes_available<=2) AS shortages,
 100.0*AVG(x.bikes_available<=2) AS shortage_pct
 FROM station_snapshots x CROSS JOIN latest l
 WHERE x.captured_at_utc>l.ts-INTERVAL 7 DAY AND x.is_renting=1 AND x.bikes_available>=0
 GROUP BY x.station_id
 HAVING COUNT(*)>=24 AND AVG(x.bikes_available<=2)>=0.25
 )
SELECT r.station_id,s.station_name,r.valid_captures,r.shortages,
 ROUND(r.shortage_pct,2) AS shortage_pct
FROM recurring r LEFT JOIN stations s USING(station_id)
ORDER BY r.shortage_pct DESC,r.station_id;
