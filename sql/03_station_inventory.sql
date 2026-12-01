SELECT s.station_id,s.station_name,x.bikes_available,
CASE WHEN x.station_id IS NULL THEN 'Missing data'
WHEN x.is_renting IS NULL OR x.is_renting=0 THEN 'Unavailable'
WHEN x.bikes_available IS NULL OR x.bikes_available<0 THEN 'Invalid data'
WHEN x.bikes_available<=2 THEN 'Replenish'
ELSE 'No immediate action' END AS action
FROM stations s LEFT JOIN station_snapshots x ON s.station_id=x.station_id
AND x.captured_at_utc=(SELECT MAX(captured_at_utc) FROM station_snapshots);