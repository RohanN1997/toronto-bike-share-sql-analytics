-- Flag a drop of at least five vehicles between valid observations no more than 60 minutes apart.
WITH observations AS (
 SELECT station_id,captured_at_utc,bikes_available,is_renting,
 LAG(bikes_available) OVER w AS previous_bikes,
 LAG(is_renting) OVER w AS previous_renting,
 LAG(captured_at_utc) OVER w AS previous_capture
 FROM station_snapshots
 WINDOW w AS (PARTITION BY station_id ORDER BY captured_at_utc)
), changes AS (
 SELECT *,bikes_available-previous_bikes AS net_change,
 TIMESTAMPDIFF(MINUTE,previous_capture,captured_at_utc) AS elapsed_minutes
 FROM observations
)
SELECT c.station_id,s.station_name,c.captured_at_utc,c.previous_bikes,
 c.bikes_available,c.net_change,c.elapsed_minutes
FROM changes c LEFT JOIN stations s USING(station_id)
WHERE c.is_renting=1 AND c.previous_renting=1
 AND c.bikes_available>=0 AND c.previous_bikes>=0
 AND c.elapsed_minutes BETWEEN 1 AND 60 AND c.net_change<=-5
ORDER BY c.net_change,c.station_id,c.captured_at_utc;
-- Net change is not the number of rentals.
