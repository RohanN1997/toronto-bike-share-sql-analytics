-- Latest network capture: renting stations with fewer than three bikes.
SELECT station_id,bikes_available,docks_available
FROM station_snapshots
WHERE captured_at_utc=(SELECT MAX(captured_at_utc) FROM station_snapshots)
AND is_renting=1 AND bikes_available BETWEEN 0 AND 2
ORDER BY bikes_available,station_id;