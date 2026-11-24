#!/usr/bin/env python3
"""Lightweight documentation checker for the Industeroids repo.

Checks:
  * Required files exist.
  * Relative Markdown links resolve.
  * Code fences are balanced.
  * No TODO/TBD/FIXME/placeholder text remains.
  * Key design constants are present in the spec/index.

Run: python3 tools/check_docs.py
Exit code 1 on errors.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"

REQUIRED = [
    "README.md",
    "docs/spec/README.md",
    "docs/spec/00-vision.md",
    "docs/spec/01-core-loop.md",
    "docs/spec/02-world-and-asteroids.md",
    "docs/spec/03-mining-and-construction.md",
    "docs/spec/04-industry.md",
    "docs/spec/05-logistics.md",
    "docs/spec/06-progression-and-economy.md",
    "docs/spec/07-experience.md",
    "docs/spec/08-content-plan.md",
    "docs/spec/09-technology.md",
    "docs/spec/10-production.md",
    "docs/spec/11-numbers-audit.md",
    "docs/spec/99-references.md",
    "LICENSE.md",
    "docs/research/00-research-plan.md",
    "docs/research/01-market-landscape.md",
    "docs/research/02-teardowns.md",
    "docs/research/03-design-synthesis.md",
    "docs/research/04-data-benchmarks.md",
]

CONSTANTS = {
    "resource unit": "1 u = 50 kg",
    "belt rates": "240",
    "co-op": "1–4",
    "engine": "Godot 4.5",
    "campaign length": "40–80",
}

LINK_RE = re.compile(r"\[[^\]]*\]\(([^)]+)\)")
PLACEHOLDER_RE = re.compile(r"\b(TODO|TBD|FIXME|XXX|lorem ipsum|placeholder)\b", re.I)


def markdown_files() -> list[Path]:
    files = [ROOT / "README.md"]
    files += sorted(DOCS.rglob("*.md"))
    return [f for f in files if f.exists()]


def check_required(errors: list[str]) -> None:
    for rel in REQUIRED:
        if not (ROOT / rel).exists():
            errors.append(f"missing required file: {rel}")


def check_links(path: Path, errors: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for match in LINK_RE.finditer(text):
        target = match.group(1).strip()
        if target.startswith(("http://", "https://", "mailto:", "#")):
            continue
        target = target.split("#", 1)[0].strip()
        if not target:
            continue
        resolved = (path.parent / target).resolve()
        if not resolved.exists():
            errors.append(f"{path.relative_to(ROOT)}: broken link -> {target}")


def check_fences(path: Path, errors: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    fences = [line for line in text.splitlines() if line.lstrip().startswith("```")]
    if len(fences) % 2 != 0:
        errors.append(f"{path.relative_to(ROOT)}: unbalanced code fence ({len(fences)} markers)")


def check_placeholders(path: Path, errors: list[str]) -> None:
    text = path.read_text(encoding="utf-8")
    for match in PLACEHOLDER_RE.finditer(text):
        line = text[:match.start()].count("\n") + 1
        errors.append(f"{path.relative_to(ROOT)}:{line}: placeholder text '{match.group(1)}'")


def check_constants(errors: list[str], warnings: list[str]) -> None:
    corpus = "\n".join(p.read_text(encoding="utf-8") for p in markdown_files())
    for name, needle in CONSTANTS.items():
        if needle not in corpus:
            errors.append(f"constant missing: {name} ({needle!r})")
    if corpus.count("1 u = 50 kg") < 2:
        warnings.append("resource unit constant appears fewer than twice")


def main() -> int:
    errors: list[str] = []
    warnings: list[str] = []
    check_required(errors)
    files = markdown_files()
    for path in files:
        check_links(path, errors)
        check_fences(path, errors)
        check_placeholders(path, errors)
    check_constants(errors, warnings)

    print(f"checked {len(files)} markdown files")
    for warning in warnings:
        print(f"WARN  {warning}")
    for error in errors:
        print(f"ERROR {error}")
    if errors:
        print(f"\nFAILED with {len(errors)} error(s)")
        return 1
    print("OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
