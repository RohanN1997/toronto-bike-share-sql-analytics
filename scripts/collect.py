"""Capture public GBFS station data into MySQL. Run repeatedly for history."""
import os, json, urllib.request
from datetime import datetime, timezone
import mysql.connector

BASE = os.getenv("GBFS_BASE", "https://tor.publicbikesystem.net/ube/gbfs/v1/")
def load(name):
    with urllib.request.urlopen(BASE.rstrip("/") + "/" + name + ".json", timeout=30) as response:
        return json.load(response)["data"]["stations"]

def main():
    info = load("station_information")
    status = load("station_status")
    captured = datetime.now(timezone.utc).replace(tzinfo=None, microsecond=0)
    db = mysql.connector.connect(host=os.getenv("MYSQL_HOST","localhost"), user=os.environ["MYSQL_USER"], password=os.environ["MYSQL_PASSWORD"], database=os.environ["MYSQL_DATABASE"])
    try:
        cur = db.cursor()
        cur.executemany("INSERT INTO stations (station_id,station_name,capacity,latitude,longitude) VALUES (%s,%s,%s,%s,%s) ON DUPLICATE KEY UPDATE station_name=VALUES(station_name),capacity=VALUES(capacity),latitude=VALUES(latitude),longitude=VALUES(longitude)", [(str(s["station_id"]),s.get("name"),s.get("capacity"),s.get("lat"),s.get("lon")) for s in info])
        cur.executemany("INSERT INTO station_snapshots (station_id,captured_at_utc,bikes_available,docks_available,is_renting) VALUES (%s,%s,%s,%s,%s) ON DUPLICATE KEY UPDATE bikes_available=VALUES(bikes_available),docks_available=VALUES(docks_available),is_renting=VALUES(is_renting)", [(str(s["station_id"]),captured,s.get("num_bikes_available"),s.get("num_docks_available"),s.get("is_renting")) for s in status])
        db.commit()
        print(f"Captured {len(status)} station observations at {captured} UTC")
    finally:
        db.close()

if __name__ == "__main__":
    main()
