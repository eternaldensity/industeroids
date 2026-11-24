# Tools

Research, validation, and balance tools. All are dependency-free Python 3 unless noted.

| Tool | Purpose |
|---|---|
| `wiki/mediawiki.py` | Cached MediaWiki client, infobox/recipe parsers, CLI |
| `wiki/factorio_dataset.py` | Factorio infobox → recipe graph + summary |
| `wiki/satisfactory_dataset.py` | Satisfactory JSON modules → recipes + summary |
| `wiki/dsp_dataset.py` | DSP Lua data → items/recipes/tech summary |
| `wiki/benchmark.py` | Generate `docs/research/04-data-benchmarks.md` |
| `market/steam_snapshot.py` | Steam Store + SteamSpy comparables snapshot |
| `check_docs.py` | Required files, links, code fences, placeholders, constants |
| `balance_check.py` | Reference-chain rates, power/heat, mass/spin, economy math |

## Run

```bash
python3 tools/check_docs.py
python3 tools/balance_check.py
python3 -m unittest discover -s tests -v
```

Data regeneration (network):

```bash
python3 tools/wiki/factorio_dataset.py
python3 tools/wiki/satisfactory_dataset.py
python3 tools/wiki/dsp_dataset.py
python3 tools/wiki/benchmark.py
python3 tools/market/steam_snapshot.py
```

Raw API caches go to `raw/` (gitignored); derived data goes to `data/` and is committed with attribution. See `docs/spec/99-references.md` for licenses and provenance.
