SELECT COUNT(*) AS valid_renting_observations,COUNT(DISTINCT station_id) AS stations,
COUNT(DISTINCT captured_at_utc) AS captures,
SUM(bikes_available<=2) AS shortage_observations,
ROUND(100*AVG(bikes_available<=2),2) AS shortage_pct,
ROUND(AVG(bikes_available),2) AS avg_bikes
FROM station_snapshots WHERE is_renting=1 AND bikes_available>=0;