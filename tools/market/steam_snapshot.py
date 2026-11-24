#!/usr/bin/env python3
"""Reproducible snapshot of comparable games from the public Steam store API.

This is a research aid, not a shipping tool. It pulls store metadata and
aggregate review summaries for a curated list of comparable titles, caches raw
responses under raw/market/, and emits a normalized JSON/CSV snapshot under
data/market/.

Usage:
    python3 tools/market/steam_snapshot.py [--refresh]

The Steam endpoints are undocumented and rate-limited; be polite. All derived
data is attributed to Valve's public store API and is used only for market
analysis.
"""
from __future__ import annotations

import argparse
import csv
import json
import time
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "raw" / "market"
OUT = ROOT / "data" / "market"
UA = "IndusteroidsResearch/1.0 (design research; contact: design@industeroids.local)"

# (appid, expected title fragment, cluster)
TITLES: list[tuple[int, str, str]] = [
    (427520, "Factorio", "factory"),
    (526870, "Satisfactory", "factory"),
    (1366540, "Dyson Sphere Program", "factory"),
    (1318690, "shapez", "factory"),
    (2162800, "shapez 2", "factory"),
    (983870, "Foundry", "factory"),
    (1457320, "Techtonica", "factory"),
    (1594320, "Captain of Industry", "factory"),
    (1127400, "Mindustry", "factory"),
    (300570, "Infinifactory", "factory"),
    (387990, "Scrap Mechanic", "factory"),
    (1456880, "Desynced", "factory"),
    (457140, "Oxygen Not Included", "management"),
    (544550, "Stationeers", "management"),
    (294100, "RimWorld", "management"),
    (846030, "ΔV", "mining"),
    (1161580, "Hardspace", "mining"),
    (359320, "Elite Dangerous", "mining"),
    (8500, "EVE Online", "mining"),
    (275850, "No Man's Sky", "mining"),
    (548430, "Deep Rock Galactic", "mining"),
    (252410, "SteamWorld Dig", "mining"),
    (571310, "SteamWorld Dig 2", "mining"),
    (1637320, "Dome Keeper", "mining"),
    (2187290, "Wall World", "mining"),
    (1106840, "Hydroneer", "mining"),
    (451340, "Gold Mining Simulator", "mining"),
    (738520, "Breathedge", "space"),
    (402710, "Osiris", "space"),
    (588210, "Hellion", "space"),
    (244850, "Space Engineers", "space"),
    (361420, "Astroneer", "space"),
    (383120, "Empyrion", "space"),
    (445220, "Avorion", "space"),
    (979110, "Space Haven", "space"),
    (1380910, "Stardeus", "space"),
    (799600, "Cosmoteer", "space"),
    (324210, "Reassembly", "space"),
    (1614550, "Astro Colony", "hybrid"),
    (1284190, "Planet Crafter", "hybrid"),
    (264710, "Subnautica", "hybrid"),
    (1716740, "Starfield", "hybrid"),
    (2321470, "Deep Rock Galactic: Survivor", "incremental"),
    (780310, "Riftbreaker", "hybrid"),
    (2309320, "Outpost", "hybrid"),
    (1603180, "Mining Mechs", "incremental"),
    (2830150, "Super Mining Mechs", "incremental"),
    (1975520, "Astronomics", "hybrid"),
    (2751340, "Astro Miner", "incremental"),
]


def fetch(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def cache_path(name: str) -> Path:
    RAW.mkdir(parents=True, exist_ok=True)
    return RAW / name


def get_json_cached(url: str, name: str, refresh: bool) -> dict | None:
    path = cache_path(name)
    if path.exists() and not refresh:
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            pass
    try:
        data = fetch(url)
    except Exception as exc:  # noqa: BLE001 - research script, fail soft
        print(f"  ! fetch failed: {url} ({exc})")
        return None
    path.write_text(json.dumps(data, indent=1), encoding="utf-8")
    time.sleep(0.7)
    return data


def flatten(appid: int, expected: str, cluster: str, details: dict, spy: dict | None) -> dict | None:
    if not details or not details.get("success"):
        return None
    d = details["data"]
    name = d.get("name", "")
    if expected.lower() not in name.lower():
        print(f"  ! appid {appid} is '{name}', expected '{expected}' - skipping")
        return None
    price = d.get("price_overview") or {}
    spy = spy or {}
    platforms = d.get("platforms") or {}
    categories = [c.get("description") for c in d.get("categories", [])]
    genres = [g.get("description") for g in d.get("genres", [])]
    return {
        "appid": appid,
        "name": name,
        "cluster": cluster,
        "release_date": (d.get("release_date") or {}).get("date"),
        "coming_soon": (d.get("release_date") or {}).get("coming_soon"),
        "price_usd": price.get("final_formatted"),
        "initial_price_usd": price.get("initial_formatted"),
        "discount_pct": price.get("discount_percent"),
        "metacritic": (d.get("metacritic") or {}).get("score"),
        "genres": genres,
        "categories": categories,
        "developers": d.get("developers"),
        "publishers": d.get("publishers"),
        "platforms": [k for k, v in platforms.items() if v],
        "steamspy_owners": spy.get("owners"),
        "steamspy_positive": spy.get("positive"),
        "steamspy_negative": spy.get("negative"),
        "steamspy_userscore": spy.get("userscore"),
        "steamspy_ccu": spy.get("ccu"),
        "steamspy_median_forever_min": spy.get("median_forever"),
        "steamspy_average_forever_min": spy.get("average_forever"),
        "steamspy_tags": list((spy.get("tags") or {}).keys())[:12],
        "short_description": d.get("short_description"),
        "source_url": f"https://store.steampowered.com/app/{appid}/",
        "fetched_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--refresh", action="store_true", help="bypass raw cache")
    args = ap.parse_args()

    rows: list[dict] = []
    for appid, expected, cluster in TITLES:
        print(f"[{appid}] {expected}")
        details = get_json_cached(
            f"https://store.steampowered.com/api/appdetails?appids={appid}&cc=us&l=english",
            f"appdetails_{appid}.json",
            args.refresh,
        )
        spy = get_json_cached(
            f"https://steamspy.com/api.php?request=appdetails&appid={appid}",
            f"steamspy_{appid}.json",
            args.refresh,
        )
        payload = (details or {}).get(str(appid))
        row = flatten(appid, expected, cluster, payload, spy)
        if row:
            rows.append(row)

    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "comparables.json").write_text(
        json.dumps(
            {
                "generated_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
                "source": "Steam Store API (public, undocumented)",
                "titles": rows,
            },
            indent=2,
        ),
        encoding="utf-8",
    )
    fields = [
        "appid", "name", "cluster", "release_date", "price_usd", "metacritic",
        "steamspy_owners", "steamspy_positive", "steamspy_negative", "steamspy_ccu",
        "steamspy_median_forever_min", "genres", "categories",
        "developers", "publishers", "short_description",
    ]
    with (OUT / "comparables.csv").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        for row in rows:
            writer.writerow({**row, "genres": "; ".join(row["genres"]), "categories": "; ".join(row["categories"])})

    print(f"\nwrote {len(rows)} titles -> {OUT}")


if __name__ == "__main__":
    main()
