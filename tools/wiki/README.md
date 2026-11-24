# Wiki research tooling

Dependency-free Python 3 tools for pulling and analysing game-wiki data. These are research instruments, not runtime dependencies of the game.

## Quick start

```bash
python3 tools/wiki/mediawiki.py sites
python3 tools/wiki/mediawiki.py search factorio "space platform"
python3 tools/wiki/mediawiki.py category satisfactory Items --limit 25
python3 tools/wiki/mediawiki.py page dsp "Iron Ingot" --infobox

# Regenerate the committed datasets and benchmark report
python3 tools/wiki/factorio_dataset.py
python3 tools/wiki/satisfactory_dataset.py
python3 tools/wiki/dsp_dataset.py
python3 tools/wiki/benchmark.py

# Tests
python3 -m unittest discover -s tests -v
```

Responses are cached under `raw/wiki/<site>/` and are gitignored. Derived JSON is written to `data/wiki/` and committed so the report is reviewable offline.

## Files

| File | Purpose |
|---|---|
| `mediawiki.py` | Cached/rate-limited MediaWiki API client, infobox parser, Factorio recipe parser, CLI |
| `factorio_dataset.py` | 566 `Infobox:*` pages → normalized recipe graph and summary |
| `satisfactory_dataset.py` | `Template:Docs{Items,Buildings,Recipes}.json` → normalized recipes and summary |
| `dsp_dataset.py` | `Module:Recipe/Data` Lua tables → items/recipes/technologies summary |
| `benchmark.py` | Combines the summaries into `docs/research/04-data-benchmarks.md` |
| `../../tools/market/steam_snapshot.py` | Steam Store + SteamSpy market snapshot for 46 comparables |

## Design constraints

- **Fail soft.** A missing page or a changed template should skip a record, not abort a run.
- **Attribute.** Wiki text is CC BY-SA; store the source URL, license note, and fetch date with derived data. Never copy whole articles into the repo.
- **Pin the snapshot.** Cache raw responses; delete the cache deliberately when refreshing, and record the date in the commit.
- **No game files.** These tools read public wiki APIs only. Do not add scripts that extract proprietary game assets.

## Known limitations

- Factorio infobox counts are not the game's full prototype registry; some entities use different templates.
- Satisfactory's 865 recipes include 546 build-gun construction recipes; do not use the raw total as a production-graph size.
- DSP is parsed with regexes from generated Lua, not a Lua interpreter; nested/edge-case tables may be missed.
- SteamSpy owner bands are estimates.

See `docs/research/04-data-benchmarks.md` for results and interpretation.
