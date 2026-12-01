WITH history AS (
SELECT station_id,captured_at_utc,bikes_available,
LAG(bikes_available) OVER(PARTITION BY station_id ORDER BY captured_at_utc) AS previous_bikes,
LAG(captured_at_utc) OVER(PARTITION BY station_id ORDER BY captured_at_utc) AS previous_capture
FROM station_snapshots)
SELECT *,bikes_available-previous_bikes AS net_change,
TIMESTAMPDIFF(MINUTE,previous_capture,captured_at_utc) AS elapsed_minutes
FROM history WHERE previous_capture IS NOT NULL ORDER BY station_id,captured_at_utc;
-- Net inventory changes are not trip counts.