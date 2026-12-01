CREATE TABLE IF NOT EXISTS stations (
 station_id VARCHAR(64) PRIMARY KEY,
 station_name VARCHAR(255), capacity INT,
 latitude DECIMAL(10,7), longitude DECIMAL(10,7)
);
CREATE TABLE IF NOT EXISTS station_snapshots (
 station_id VARCHAR(64) NOT NULL,
 captured_at_utc DATETIME NOT NULL,
 bikes_available INT, docks_available INT, is_renting BOOLEAN,
 PRIMARY KEY (station_id,captured_at_utc),
 INDEX idx_capture (captured_at_utc)
);