#!/usr/bin/env python3
"""Validate the isolated DEMO fixture; never reads or exports real records."""
import json
from pathlib import Path

p = Path("demo/sample-record.json")
record = json.loads(p.read_text(encoding="utf-8"))
required = {"record_id", "record_type", "created_at", "data_class", "schema_version", "payload"}
missing = required - record.keys()
assert not missing, f"Missing fields: {sorted(missing)}"
assert record["data_class"] == "DEMO", "Refusing non-DEMO fixture"
assert record["schema_version"] == "1.0.0"
assert record["record_type"] in {"visit", "customer", "follow_up", "plan", "daily_review", "goal", "other"}
assert isinstance(record["payload"], dict)
assert record["record_id"].startswith("DEMO-")
print("PASS: isolated DEMO record structure is valid; no REAL data was accessed.")
