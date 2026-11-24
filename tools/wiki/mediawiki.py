#!/usr/bin/env python3
"""Small, dependency-free MediaWiki client for design research.

Features:
  * Cached, rate-limited access to several game wikis.
  * Wikitext and category helpers.
  * A tolerant infobox parser (top-level template arguments only).
  * A Factorio recipe-string parser.
  * CLI for quick reconnaissance.

Examples:
    python3 tools/wiki/mediawiki.py search factorio "space platform"
    python3 tools/wiki/mediawiki.py category satisfactory Items --limit 20
    python3 tools/wiki/mediawiki.py page dsp "Iron Ingot"

The client caches JSON responses under raw/wiki/<site>/ and never writes to the
wikis. Respect each wiki's license when reusing text; derived statistics in
data/wiki/ are attributed in docs/research/04-data-benchmarks.md.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any, Iterable

ROOT = Path(__file__).resolve().parents[2]
CACHE = ROOT / "raw" / "wiki"
UA = "IndusteroidsResearch/1.0 (design research; contact: design@industeroids.local)"

SITES: dict[str, dict[str, str]] = {
    "factorio": {
        "api": "https://wiki.factorio.com/api.php",
        "name": "Official Factorio Wiki",
        "license": "CC BY-SA 3.0 (wiki content); Factorio assets (c) Wube",
    },
    "satisfactory": {
        "api": "https://satisfactory.wiki.gg/api.php",
        "name": "Satisfactory Wiki (wiki.gg)",
        "license": "CC BY-SA 4.0 unless otherwise noted",
    },
    "drg": {
        "api": "https://deeprockgalactic.wiki.gg/api.php",
        "name": "Deep Rock Galactic Wiki (wiki.gg)",
        "license": "CC BY-SA 4.0 unless otherwise noted",
    },
    "dsp": {
        "api": "https://dyson-sphere-program.fandom.com/api.php",
        "name": "Dyson Sphere Program Wiki (Fandom)",
        "license": "CC BY-SA 3.0 unless otherwise noted",
    },
}


class MediaWikiError(RuntimeError):
    pass


class MediaWiki:
    def __init__(self, site: str, *, delay: float = 0.35, refresh: bool = False):
        if site not in SITES:
            raise MediaWikiError(f"unknown site '{site}' (choose from {', '.join(SITES)})")
        self.site = site
        self.config = SITES[site]
        self.delay = delay
        self.refresh = refresh
        self._last_call = 0.0
        self.cache_dir = CACHE / site
        self.cache_dir.mkdir(parents=True, exist_ok=True)

    # ------------------------------------------------------------------ core
    def _cache_key(self, params: dict[str, Any]) -> str:
        canonical = urllib.parse.urlencode(sorted((k, str(v)) for k, v in params.items()))
        return hashlib.sha1(canonical.encode()).hexdigest()[:20]

    def api(self, params: dict[str, Any], *, use_cache: bool = True) -> dict[str, Any]:
        params = {**params, "format": "json", "formatversion": "2"}
        key_params = dict(params)
        key_params.pop("format", None)
        key_params.pop("formatversion", None)
        path = self.cache_dir / f"{self._cache_key(key_params)}.json"
        if use_cache and not self.refresh and path.exists():
            return json.loads(path.read_text(encoding="utf-8"))

        wait = self.delay - (time.monotonic() - self._last_call)
        if wait > 0:
            time.sleep(wait)
        body = urllib.parse.urlencode(params).encode()
        for attempt in range(4):
            try:
                req = urllib.request.Request(
                    self.config["api"], data=body,
                    headers={"User-Agent": UA, "Content-Type": "application/x-www-form-urlencoded"},
                )
                with urllib.request.urlopen(req, timeout=60) as resp:
                    data = json.loads(resp.read().decode("utf-8"))
                self._last_call = time.monotonic()
                if "error" in data:
                    raise MediaWikiError(f"{self.site}: {data['error'].get('info', data['error'])}")
                path.write_text(json.dumps(data), encoding="utf-8")
                return data
            except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as exc:
                self._last_call = time.monotonic()
                if attempt == 3:
                    raise MediaWikiError(f"{self.site}: request failed after retries: {exc}") from exc
                time.sleep(1.5 * (attempt + 1))
        raise MediaWikiError("unreachable")

    def query(self, **params: Any) -> dict[str, Any]:
        return self.api({"action": "query", **params})

    # --------------------------------------------------------------- helpers
    def search(self, text: str, limit: int = 10) -> list[str]:
        data = self.query(list="search", srsearch=text, srlimit=limit)
        return [hit["title"] for hit in data.get("query", {}).get("search", [])]

    def page_wikitext(self, title: str) -> str:
        data = self.api({"action": "parse", "page": title, "prop": "wikitext"})
        return data.get("parse", {}).get("wikitext", "")

    def raw_page(self, title: str) -> str:
        """Fetch a page's raw text (works for .json/.lua data pages on wiki.gg)."""
        url = self.config["api"].replace("api.php", "") + urllib.parse.quote(title.replace(" ", "_"))
        url += "?action=raw"
        key = hashlib.sha1(url.encode()).hexdigest()[:20]
        path = self.cache_dir / f"raw_{key}.txt"
        if not self.refresh and path.exists():
            return path.read_text(encoding="utf-8")
        wait = self.delay - (time.monotonic() - self._last_call)
        if wait > 0:
            time.sleep(wait)
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=60) as resp:
            text = resp.read().decode("utf-8")
        self._last_call = time.monotonic()
        path.write_text(text, encoding="utf-8")
        return text

    def category_members(self, category: str, *, namespace: int | None = None,
                         limit: int | None = None) -> list[str]:
        title = category if category.startswith("Category:") else f"Category:{category}"
        out: list[str] = []
        cont: dict[str, Any] = {}
        while True:
            params: dict[str, Any] = {
                "action": "query", "list": "categorymembers",
                "cmtitle": title, "cmlimit": "500", **cont,
            }
            if namespace is not None:
                params["cmnamespace"] = namespace
            data = self.api(params)
            out.extend(m["title"] for m in data.get("query", {}).get("categorymembers", []))
            if limit and len(out) >= limit:
                return out[:limit]
            if "continue" not in data:
                return out
            cont = data["continue"]

    def pages_wikitext(self, titles: Iterable[str], *, chunk: int = 40) -> dict[str, str]:
        result: dict[str, str] = {}
        titles = list(titles)
        for i in range(0, len(titles), chunk):
            batch = titles[i:i + chunk]
            data = self.api({
                "action": "query", "prop": "revisions", "rvprop": "content",
                "rvslots": "main", "titles": "|".join(batch),
            })
            for page in data.get("query", {}).get("pages", []):
                if "missing" in page:
                    continue
                revs = page.get("revisions") or []
                if not revs:
                    continue
                slots = revs[0].get("slots", {})
                main = slots.get("main", {})
                result[page["title"]] = main.get("*") or main.get("content") or ""
        return result


# ---------------------------------------------------------------- wikitext
def _split_top_level(text: str, sep: str) -> list[str]:
    """Split on a separator that is not inside {{...}}, [[...]], {{{...}}} or <...>."""
    parts: list[str] = []
    buf: list[str] = []
    braces = brackets = angles = 0
    i = 0
    while i < len(text):
        if text.startswith("{{", i):
            braces += 1
            buf.append("{{")
            i += 2
            continue
        if text.startswith("}}", i):
            braces = max(0, braces - 1)
            buf.append("}}")
            i += 2
            continue
        if text.startswith("[[", i):
            brackets += 1
            buf.append("[[")
            i += 2
            continue
        if text.startswith("]]", i):
            brackets = max(0, brackets - 1)
            buf.append("]]")
            i += 2
            continue
        ch = text[i]
        if ch == "<":
            angles += 1
        elif ch == ">" and angles:
            angles -= 1
        if ch == sep and braces == 0 and brackets == 0 and angles == 0:
            parts.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
        i += 1
    parts.append("".join(buf))
    return parts


def parse_infobox(wikitext: str) -> dict[str, str]:
    """Return top-level key/value pairs from the first {{Infobox ...}} block.

    Tolerant of nested templates and links. Values are stripped of surrounding
    whitespace but otherwise left as wikitext. First occurrence wins.
    """
    start = wikitext.find("{{Infobox")
    if start < 0:
        return {}
    depth = 0
    i = start
    while i < len(wikitext):
        if wikitext.startswith("{{", i):
            depth += 1
            i += 2
            continue
        if wikitext.startswith("}}", i):
            depth -= 1
            i += 2
            if depth == 0:
                break
            continue
        i += 1
    body = wikitext[start + len("{{Infobox"):i - 2]
    fields: dict[str, str] = {}
    for part in _split_top_level(body, "|")[1:] if body.startswith("|") else _split_top_level(body, "|"):
        if not part.strip():
            continue
        eq = _split_top_level(part, "=")
        if len(eq) < 2:
            continue
        key = eq[0].strip().lower()
        value = "=".join(eq[1:]).strip()
        if key and key not in fields:
            fields[key] = value
    return fields


def parse_factorio_recipe(value: str) -> dict[str, Any] | None:
    """Parse strings like ``Time, 6 + Copper cable, 4 = Advanced circuit, 2``.

    Returns ``{"time": 6.0, "inputs": [(name, amount)], "outputs": [...]}`` or
    None if the string does not look like a recipe.
    """
    if not value or "time" not in value.lower():
        return None
    halves = _split_top_level(value, "=")
    lhs = halves[0]
    rhs = halves[1] if len(halves) > 1 else ""
    inputs: list[tuple[str, float]] = []
    time_s = 0.0
    for token in _split_top_level(lhs, "+"):
        token = token.strip()
        if not token:
            continue
        bits = [b.strip() for b in _split_top_level(token, ",")]
        if len(bits) < 2:
            continue
        if bits[0].lower() == "time":
            try:
                time_s = float(bits[1])
            except ValueError:
                continue
        else:
            try:
                inputs.append((clean_markup(bits[0]), float(bits[1])))
            except ValueError:
                continue
    outputs: list[tuple[str, float]] = []
    for token in _split_top_level(rhs, "+") if rhs else []:
        bits = [b.strip() for b in _split_top_level(token, ",")]
        if len(bits) >= 2:
            try:
                outputs.append((clean_markup(bits[0]), float(bits[1])))
            except ValueError:
                pass
    if not inputs:
        return None
    return {"time": time_s, "inputs": inputs, "outputs": outputs}


def clean_markup(text: str) -> str:
    """Remove common inline templates and links, leaving readable text."""
    text = re.sub(r"\{\{(?:Translation|Quality|ItemLink)\|([^}|]*)[^}]*\}\}", r"\1", text)
    text = re.sub(r"\[\[([^|\]]*)\|([^\]]*)\]\]", r"\2", text)
    text = re.sub(r"\[\[([^\]]*)\]\]", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text)
    return text.strip()


def split_list(value: str) -> list[str]:
    """Split an infobox ``A + B + C`` list into cleaned names."""
    if not value:
        return []
    return [clean_markup(p) for p in _split_top_level(value, "+") if clean_markup(p)]


# --------------------------------------------------------------------- CLI
def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    sub.add_parser("sites", help="list configured wikis")

    p = sub.add_parser("search", help="search a wiki")
    p.add_argument("site", choices=SITES)
    p.add_argument("query")
    p.add_argument("--limit", type=int, default=10)

    p = sub.add_parser("page", help="print wikitext or parsed infobox")
    p.add_argument("site", choices=SITES)
    p.add_argument("title")
    p.add_argument("--raw", action="store_true", help="print raw wikitext")
    p.add_argument("--infobox", action="store_true", help="print parsed infobox JSON")

    p = sub.add_parser("category", help="list category members")
    p.add_argument("site", choices=SITES)
    p.add_argument("category")
    p.add_argument("--limit", type=int)
    p.add_argument("--namespace", type=int)

    args = ap.parse_args(argv)
    if args.cmd == "sites":
        for slug, cfg in SITES.items():
            print(f"{slug:14} {cfg['name']:40} {cfg['api']}")
        return 0
    wiki = MediaWiki(args.site)
    if args.cmd == "search":
        for title in wiki.search(args.query, args.limit):
            print(title)
    elif args.cmd == "page":
        text = wiki.page_wikitext(args.title)
        if args.infobox:
            print(json.dumps(parse_infobox(text), indent=2, ensure_ascii=False))
        elif args.raw:
            print(text)
        else:
            print(text[:4000])
    elif args.cmd == "category":
        for title in wiki.category_members(args.category, namespace=args.namespace, limit=args.limit):
            print(title)
    return 0


if __name__ == "__main__":
    sys.exit(main())
