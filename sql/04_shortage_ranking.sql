WITH metrics AS (
SELECT station_id,COUNT(*) AS observations,
SUM(CASE WHEN bikes_available<=2 THEN 1 ELSE 0 END) AS shortages,
100.0*AVG(CASE WHEN bikes_available<=2 THEN 1 ELSE 0 END) AS shortage_pct
FROM station_snapshots
WHERE is_renting=1 AND bikes_available>=0
GROUP BY station_id
)
SELECT *,DENSE_RANK() OVER (ORDER BY shortage_pct DESC) AS shortage_rank
FROM metrics ORDER BY shortage_rank,station_id;