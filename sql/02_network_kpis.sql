SELECT COUNT(*) AS observations, COUNT(DISTINCT station_id) AS stations,
COUNT(DISTINCT captured_at_utc) AS captures,
MIN(captured_at_utc) AS first_capture, MAX(captured_at_utc) AS last_capture
FROM station_snapshots;