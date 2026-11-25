#!/usr/bin/env python3
"""Sanity-check the spec's reference numbers and formulas.

This is a consistency test, not a balance simulation. It catches the kind of
drift that happens when a rate is changed in one chapter but not another.

Run: python3 tools/balance_check.py
"""
from __future__ import annotations

import math
import sys


def machine_rate(output_qty: float, speed: float, time_s: float) -> float:
    return output_qty * speed * 60.0 / time_s


def belt_rate(speed_m_s: float, density_u_m: float) -> float:
    return speed_m_s * density_u_m * 60.0


def radiator_kw(area_m2: float, temp_k: float, cleanliness: float = 1.0) -> float:
    return 5.0 * area_m2 * (temp_k / 400.0) ** 4 * cleanliness


def main() -> int:
    checks: list[tuple[str, float, float]] = []

    # Reference chain rates (04-industry.md §5.2)
    checks.append(("furnace output", machine_rate(20, 1.0, 12), 100.0))
    checks.append(("arc furnace output", machine_rate(20, 1.0, 4), 300.0))
    checks.append(("crusher rate", 600.0, 600.0))
    checks.append(("belt Mk I", belt_rate(2.0, 2.0), 240.0))
    checks.append(("belt Mk II", belt_rate(4.0, 3.0), 720.0))
    checks.append(("belt Mk III", belt_rate(6.0, 5.0), 1800.0))
    checks.append(("belt Mk IV", belt_rate(8.0, 7.5), 3600.0))

    # Reference chain: 600 ore -> 480 concentrate -> 480 ingot (5 furnaces).
    concentrate = 600.0 * 0.8
    furnaces_needed = concentrate / 100.0
    checks.append(("reference concentrate", concentrate, 480.0))
    checks.append(("reference furnaces", math.ceil(furnaces_needed), 5.0))
    checks.append(("reference ingot (5 furnaces)", 5 * 100.0, 500.0))
    checks.append(("reference ingot (480 feed)", min(5 * 100.0, concentrate), 480.0))

    # Power/heat totals from 04-industry.md §5.2
    power = 25 + 15 + 5 * 60 + 150 + 250
    heat = 15 + 10 + 5 * 40 + 100 + 150
    checks.append(("reference power kW", power, 740.0))
    checks.append(("reference heat kW", heat, 475.0))
    checks.append(("reference radiator m2 @400K", heat / 5.0, 95.0))

    # Heat formula spot checks (03/04)
    checks.append(("radiator 400K 1m2", radiator_kw(1, 400), 5.0))
    checks.append(("radiator 600K 1m2", radiator_kw(1, 600), 25.3,))
    checks.append(("radiator 800K 1m2", radiator_kw(1, 800), 80.0))

    # Mass/inertia example (03-mining-and-construction.md §4.5)
    radius = 25.0
    density = 2.5  # t/m3
    mass_t = 4.0 / 3.0 * math.pi * radius**3 * density
    inertia = 0.4 * mass_t * 1000 * 16.0**2  # kg m2, radius of gyration 16 m
    checks.append(("asteroid mass t", mass_t, 163_600.0))
    # Spin change: I' = 0.64 I (20% mass removed from outer shell)
    checks.append(("spin after 20% removal rpm", 0.5 / 0.64, 0.78125))
    checks.append(("inertia scale", inertia / 1e10, 1.675))

    # Gravity: a = w^2 r, 2 rpm at 30 m
    omega = 2 * math.pi * 2 / 60
    checks.append(("spin gravity 2rpm 30m", omega**2 * 30, 1.316))

    # Economy example (06-progression-and-economy.md §9)
    revenue = 8000 * 80 + 2000 * 5
    costs = 3 * 2000 + 400 * 80 + 20000
    checks.append(("first claim net", revenue - costs, 592000.0))

    # Vertical Slice starter-claim chain & micro-economy (04 §5.1.1, 06 §5.0, 11 §1.1)
    checks.append(("VS furnace ingot rate", machine_rate(10, 1.0, 6.0), 100.0))
    checks.append(("VS furnace steel rate", machine_rate(8, 1.0, 6.0), 80.0))
    checks.append(("VS fabricator beam rate", machine_rate(2, 1.0, 4.0), 30.0))
    checks.append(("VS 10 iron -> ingot value cr", 10 * 5.0, 50.0))
    checks.append(("VS 10 iron + 5 ice -> steel value cr", 8 * 12.0, 96.0))
    checks.append(("VS 8 steel -> 4 beam spot value cr", 4 * 30.0, 120.0))
    checks.append(("VS charter 6 beams payout cr", 400.0, 400.0))
    checks.append(("VS 18m asteroid mass t (24405 vox)", 24405 * 2.5, 61012.5))

    # Alpha Phase 1 Cold Forge chain (04 §5.1.2, docs/alpha.md)
    checks.append(("Alpha crusher ore rate", machine_rate(10, 1.0, 2.0), 300.0))
    checks.append(("Alpha crusher concentrate rate", machine_rate(8, 1.0, 2.0), 240.0))
    checks.append(("Alpha arc steel rate", machine_rate(12, 1.0, 4.0), 180.0))
    checks.append(("Alpha assembler frame rate", machine_rate(1, 1.0, 3.0), 20.0))
    checks.append(("Alpha sinter brick rate", machine_rate(2, 1.0, 2.0), 60.0))
    checks.append(("Alpha furnace conc ingot rate", machine_rate(14, 1.0, 6.0), 140.0))
    checks.append(("Alpha furnace conc steel rate", machine_rate(10, 1.0, 6.0), 100.0))
    checks.append(("Alpha cold forge reward cr", 900.0, 900.0))

    # Alpha Phase 5 electronics chain (04 §5.1.3, docs/alpha_a5.md)
    checks.append(("A5 copper ingot rate", machine_rate(10, 1.0, 6.0), 100.0))
    checks.append(("A5 wafer rate", machine_rate(8, 1.0, 6.0), 80.0))
    checks.append(("A5 wire rate", machine_rate(10, 1.0, 2.0), 300.0))
    checks.append(("A5 circuit rate", machine_rate(4, 1.0, 3.0), 80.0))
    checks.append(("A5 control unit rate", machine_rate(1, 1.0, 4.0), 15.0))
    checks.append(("A5 electronics reward cr", 1200.0, 1200.0))

    failures = 0
    print(f"{'check':38} {'actual':>12} {'expected':>12}  result")
    for name, actual, expected, *rest in checks:
        tol = rest[0] if rest else max(0.01, abs(expected) * 0.01)
        ok = abs(actual - expected) <= tol
        if not ok:
            failures += 1
        print(f"{name:38} {actual:12.3f} {expected:12.3f}  {'ok' if ok else 'FAIL'}")

    print(f"\n{len(checks) - failures}/{len(checks)} checks passed")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
