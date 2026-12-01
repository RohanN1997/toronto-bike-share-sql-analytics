SELECT COUNT(*) AS observations,
SUM(CASE WHEN x.bikes_available IS NULL OR x.bikes_available<0 THEN 1 ELSE 0 END) AS invalid_bikes,
SUM(CASE WHEN x.docks_available IS NULL OR x.docks_available<0 THEN 1 ELSE 0 END) AS invalid_docks,
SUM(CASE WHEN s.station_id IS NULL THEN 1 ELSE 0 END) AS unmatched_stations
FROM station_snapshots x LEFT JOIN stations s USING(station_id);