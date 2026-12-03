-- Decision-support report: latest shortages plus seven-day historical persistence.
-- Proposed thresholds, not operator policy. At least 24 valid captures to label history.
WITH latest AS (
    SELECT MAX(captured_at_utc) AS ts FROM station_snapshots
), history AS (
    SELECT x.station_id, COUNT(*) AS valid_captures,
           SUM(x.bikes_available <= 2) AS shortage_captures,
           100.0 * AVG(x.bikes_available <= 2) AS shortage_pct
    FROM station_snapshots x CROSS JOIN latest l
    WHERE x.captured_at_utc > l.ts - INTERVAL 7 DAY
      AND x.is_renting = 1 AND x.bikes_available >= 0
    GROUP BY x.station_id
), queue AS (
    SELECT s.station_id, s.station_name, s.latitude, s.longitude,
           x.captured_at_utc, x.bikes_available, x.docks_available,
           h.valid_captures, ROUND(h.shortage_pct,2) AS shortage_pct,
           CASE
               WHEN x.bikes_available = 0 THEN 'P1 - empty'
               WHEN x.bikes_available <= 2 THEN 'P2 - low inventory'
           END AS priority,
           CASE WHEN h.valid_captures >= 24 AND h.shortage_pct >= 25
                THEN 'Recurring shortage'
                WHEN h.valid_captures >= 24 THEN 'Below recurrence threshold'
                ELSE 'Insufficient history' END AS history_flag
    FROM latest l JOIN station_snapshots x ON x.captured_at_utc=l.ts
    JOIN stations s ON s.station_id=x.station_id
    LEFT JOIN history h ON h.station_id=x.station_id
    WHERE x.is_renting=1 AND x.bikes_available BETWEEN 0 AND 2
)
SELECT * FROM queue
ORDER BY bikes_available, CASE WHEN valid_captures >= 24 THEN shortage_pct END DESC,
         station_id;
