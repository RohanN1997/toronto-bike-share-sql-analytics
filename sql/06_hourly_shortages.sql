-- Requires MySQL named time zone tables for America/Toronto.
WITH latest AS (SELECT MAX(captured_at_utc) AS ts FROM station_snapshots)
SELECT HOUR(CONVERT_TZ(captured_at_utc,'+00:00','America/Toronto')) AS local_hour,
COUNT(*) AS observations,COUNT(DISTINCT station_id) AS stations,
SUM(bikes_available<=2) AS shortages,ROUND(100*AVG(bikes_available<=2),2) AS shortage_pct
FROM station_snapshots CROSS JOIN latest
WHERE captured_at_utc>ts-INTERVAL 7 DAY AND is_renting=1 AND bikes_available>=0
GROUP BY local_hour ORDER BY local_hour;