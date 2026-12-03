"""Verify the published business queries against a disposable MySQL fixture."""
import os
from pathlib import Path
from decimal import Decimal
import mysql.connector

ROOT = Path(__file__).resolve().parents[1]
db = mysql.connector.connect(host=os.getenv("MYSQL_HOST","127.0.0.1"),
    user=os.environ["MYSQL_USER"],password=os.environ["MYSQL_PASSWORD"],
    database=os.environ["MYSQL_DATABASE"])
def query(path):
    cur = db.cursor(dictionary=True)
    try:
        cur.execute((ROOT / path).read_text())
        return cur.fetchall()
    finally:
        cur.close()
try:
    kpi = query("sql/09_final_kpis.sql")[0]
    assert int(kpi["valid_renting_observations"]) == 72, kpi
    assert int(kpi["stations"]) == 3 and int(kpi["captures"]) == 24, kpi
    assert int(kpi["shortage_observations"]) == 20, kpi
    assert Decimal(str(kpi["shortage_pct"])) == Decimal("27.78"), kpi
    assert Decimal(str(kpi["avg_bikes"])) == Decimal("8.71"), kpi
    dispatch = query("sql/10_dispatch_priority.sql")
    assert [x["station_id"] for x in dispatch] == ["DEMO_A","DEMO_B"], dispatch
    assert [Decimal(str(x["shortage_pct"])) for x in dispatch] == [Decimal("54.17"),Decimal("29.17")], dispatch
    recur = query("sql/13_recurring_shortages.sql")
    assert [x["station_id"] for x in recur] == ["DEMO_A","DEMO_B"], recur
    decline = query("sql/12_inventory_declines.sql")
    assert len(decline) == 2, decline
    print("Synthetic acceptance checks passed. No live-data claim.")
finally:
    db.close()
