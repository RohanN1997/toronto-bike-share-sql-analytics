-- Compare tie handling for historical shortage rates.
WITH metrics AS (
 SELECT station_id, COUNT(*) AS valid_captures,
 SUM(bikes_available<=2) AS shortages,
 100.0*AVG(bikes_available<=2) AS shortage_rate
 FROM station_snapshots WHERE is_renting=1 AND bikes_available>=0
 GROUP BY station_id
)
SELECT station_id, valid_captures, shortages, ROUND(shortage_rate,2) AS shortage_pct,
 RANK() OVER (ORDER BY shortage_rate DESC) AS station_rank,
 DENSE_RANK() OVER (ORDER BY shortage_rate DESC) AS dense_ranking,
 ROW_NUMBER() OVER (ORDER BY shortage_rate DESC, station_id) AS row_num
FROM metrics ORDER BY row_num;
