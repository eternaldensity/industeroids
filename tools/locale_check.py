#!/usr/bin/env python3
"""Validate localization CSV key parity and basic formatting."""
import csv, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
LOC = ROOT / "data" / "localization"
def load(p):
    with p.open(newline="", encoding="utf-8") as f:
        rows = list(csv.reader(f))
    if not rows:
        return {}, []
    header = rows[0]
    data = {}
    dupes = []
    for row in rows[1:]:
        if not row or not row[0].strip():
            continue
        key = row[0].strip()
        if key in data:
            dupes.append(key)
        data[key] = row[1] if len(row) > 1 else ""
    return data, dupes
def main() -> int:
    files = sorted(LOC.glob("*.csv"))
    if not files:
        print("no localization files"); return 1
    base_name = "en.csv"
    base_path = LOC / base_name
    if not base_path.exists():
        print("missing en.csv"); return 1
    base, dupes = load(base_path)
    ok = True
    for d in dupes:
        print(f"duplicate key in {base_name}: {d}"); ok = False
    for p in files:
        data, dupes = load(p)
        for d in dupes:
            print(f"duplicate key in {p.name}: {d}"); ok = False
        missing = sorted(set(base) - set(data))
        extra = sorted(set(data) - set(base))
        if missing:
            print(f"{p.name}: missing {len(missing)} keys ({missing[:3]}…)"); ok = False
        if extra:
            print(f"{p.name}: extra {len(extra)} keys ({extra[:3]}…)"); ok = False
        for k, v in data.items():
            if not v.strip():
                print(f"{p.name}: empty value for {k}"); ok = False
    print(f"checked {len(files)} locales, {len(base)} keys")
    print("OK" if ok else "FAILED")
    return 0 if ok else 1
if __name__ == "__main__":
    sys.exit(main())
