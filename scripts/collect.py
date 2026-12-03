"""Load Toronto GBFS station information and availability into MySQL 8."""
import json
import os
import urllib.request
from datetime import datetime, timezone

DEFAULT_FEED = "https://toronto.publicbikesystem.net/customer/gbfs/v3.0/gbfs.json"

def read_json(url):
    with urllib.request.urlopen(url, timeout=30) as response:
        return json.load(response)

def discover(doc):
    data = doc["data"]
    if "feeds" not in data:
        data = data.get("en") or next(iter(data.values()))
    return {item["name"]: item["url"] for item in data["feeds"]}

def localized_name(name):
    if isinstance(name, list):
        return next((x["text"] for x in name if x.get("language") == "en"),
                    name[0]["text"] if name else None)
    return name

def station_row(s):
    return (str(s["station_id"]), localized_name(s.get("name")), s.get("capacity"),
            s.get("lat"), s.get("lon"))

def status_row(s, captured):
    bikes = s.get("num_vehicles_available", s.get("num_bikes_available"))
    renting = s.get("is_renting")
    return (str(s["station_id"]), captured, bikes, s.get("num_docks_available"),
            None if renting is None else int(renting))

def main():
    import mysql.connector
    feeds = discover(read_json(os.getenv("GBFS_URL", DEFAULT_FEED)))
    info = read_json(feeds["station_information"])["data"]["stations"]
    status = read_json(feeds["station_status"])["data"]["stations"]
    if not info or not status:
        raise ValueError("Empty station feed; refusing to write a capture")
    captured = datetime.now(timezone.utc).replace(tzinfo=None, microsecond=0)
    db = mysql.connector.connect(host=os.getenv("MYSQL_HOST", "localhost"),
        user=os.environ["MYSQL_USER"], password=os.environ["MYSQL_PASSWORD"],
        database=os.environ["MYSQL_DATABASE"])
    try:
        cur = db.cursor()
        cur.executemany("""INSERT INTO stations
            (station_id,station_name,capacity,latitude,longitude)
            VALUES (%s,%s,%s,%s,%s)
            ON DUPLICATE KEY UPDATE station_name=VALUES(station_name),
            capacity=VALUES(capacity),latitude=VALUES(latitude),longitude=VALUES(longitude)""",
            [station_row(s) for s in info])
        cur.executemany("""INSERT INTO station_snapshots
            (station_id,captured_at_utc,bikes_available,docks_available,is_renting)
            VALUES (%s,%s,%s,%s,%s)
            ON DUPLICATE KEY UPDATE bikes_available=VALUES(bikes_available),
            docks_available=VALUES(docks_available),is_renting=VALUES(is_renting)""",
            [status_row(s,captured) for s in status])
        db.commit()
        print(f"Captured {len(status)} observations at {captured} UTC")
    finally:
        db.close()

if __name__ == "__main__":
    main()
