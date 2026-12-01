WITH inventory AS (
SELECT s.station_id,s.station_name,x.bikes_available,s.capacity,
100.0*x.bikes_available/NULLIF(s.capacity,0) AS fill_pct
FROM stations s JOIN station_snapshots x USING(station_id)
WHERE x.captured_at_utc=(SELECT MAX(captured_at_utc) FROM station_snapshots)
AND x.is_renting=1 AND s.capacity>0 AND x.bikes_available BETWEEN 0 AND s.capacity)
SELECT *,CASE WHEN fill_pct<=20 THEN 'Replenish' WHEN fill_pct>=80 THEN 'Potential source' ELSE 'Balanced' END AS priority
FROM inventory ORDER BY fill_pct;