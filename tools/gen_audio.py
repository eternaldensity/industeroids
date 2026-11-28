#!/usr/bin/env python3
"""Generate the placeholder-free procedural audio set for Industeroids.

All files are deterministic, loopable where noted, and require no external
samples. Output: game/audio/*.wav (mono, 22050 Hz, 16-bit PCM).

Run: python3 tools/gen_audio.py
"""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "game" / "audio"
RATE = 22050


def write_wav(name: str, samples: list[float]) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = 0.85 / peak
    frames = bytearray()
    for s in samples:
        v = int(max(-1.0, min(1.0, s * scale)) * 32767)
        frames += struct.pack("<h", v)
    with wave.open(str(OUT / name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(frames)
    print(f"wrote {name}: {len(samples) / RATE:.2f}s")


def seconds(sec: float) -> int:
    return int(RATE * sec)


def loop_crossfade(samples: list[float], fade: float = 0.08) -> list[float]:
    n = seconds(fade)
    if n * 2 >= len(samples):
        return samples
    for i in range(n):
        a = 0.5 * (1.0 - math.cos(math.pi * i / n))
        samples[i] = samples[i] * a + samples[-n + i] * (1.0 - a)
    return samples[:-n]


def fade_edges(samples: list[float], fade: float = 0.01) -> list[float]:
    n = min(seconds(fade), len(samples) // 2)
    for i in range(n):
        a = i / n
        samples[i] *= a
        samples[-1 - i] *= a
    return samples


def low_noise(n: int, rng: random.Random, smoothing: float = 0.995) -> list[float]:
    out = []
    v = 0.0
    for _ in range(n):
        v = v * smoothing + rng.uniform(-1.0, 1.0) * (1.0 - smoothing)
        out.append(v)
    return out


def make_ambience() -> None:
    n = seconds(12.0)
    rng = random.Random(7)
    noise = low_noise(n, rng, 0.999)
    out = []
    for i in range(n):
        t = i / RATE
        drone = (
            0.30 * math.sin(2 * math.pi * 55.0 * t)
            + 0.18 * math.sin(2 * math.pi * 82.5 * t + 0.7)
            + 0.10 * math.sin(2 * math.pi * 110.0 * t + 1.9)
        )
        slow = 0.85 + 0.15 * math.sin(2 * math.pi * t / 12.0)
        out.append((drone + 0.08 * noise[i]) * slow)
    write_wav("ambience.wav", loop_crossfade(out, 0.8))


def make_drill() -> None:
    n = seconds(2.0)
    rng = random.Random(11)
    noise = low_noise(n, rng, 0.93)
    out = []
    for i in range(n):
        t = i / RATE
        motor = (
            0.45 * math.sin(2 * math.pi * 90.0 * t)
            + 0.22 * math.sin(2 * math.pi * 180.0 * t + 0.4)
            + 0.12 * math.sin(2 * math.pi * 270.0 * t + 1.2)
        )
        grind = 0.16 * noise[i]
        pulse = 0.85 + 0.15 * math.sin(2 * math.pi * 8.0 * t)
        out.append((motor + grind) * pulse)
    write_wav("drill_loop.wav", loop_crossfade(out, 0.2))


def make_furnace() -> None:
    n = seconds(3.0)
    rng = random.Random(23)
    noise = low_noise(n, rng, 0.997)
    out = []
    crackle = 0.0
    for i in range(n):
        t = i / RATE
        if rng.random() < 0.0003:
            crackle = rng.uniform(0.15, 0.4)
        crackle *= 0.995
        roar = (
            0.35 * math.sin(2 * math.pi * 45.0 * t)
            + 0.18 * math.sin(2 * math.pi * 90.0 * t + 1.4)
        )
        breath = 0.8 + 0.2 * math.sin(2 * math.pi * t / 1.5)
        out.append((roar + 0.12 * noise[i] + crackle * 0.25) * breath)
    write_wav("furnace_loop.wav", loop_crossfade(out, 0.3))


def make_belt() -> None:
    beat = int(0.25 * RATE)          # integer samples per beat (was 5512.5 -> drift)
    n = beat * 4
    rng = random.Random(31)
    noise = low_noise(n, rng, 0.95)
    out = []
    for i in range(n):
        t = i / RATE
        hum = 0.35 * math.sin(2 * math.pi * 120.0 * t) + 0.12 * math.sin(2 * math.pi * 240.0 * t + 0.8)
        click = 0.0
        phase_i = i % beat
        phase = phase_i / RATE
        if phase < 0.012:
            click = 0.35 * math.exp(-phase * 300.0)
        out.append(hum + click + 0.04 * noise[i])
    # In-place crossfade over one full beat so the loop seam is seamless without
    # changing the loop length (which would break the beat grid).
    fade = beat
    for i in range(fade):
        a = 0.5 * (1.0 - math.cos(math.pi * i / fade))
        out[i] = out[i] * a + out[-fade + i] * (1.0 - a)
    write_wav("belt_loop.wav", out)


def make_scan() -> None:
    n = seconds(0.8)
    out = []
    for i in range(n):
        t = i / RATE
        f = 1800.0 * math.exp(-t * 2.4) + 280.0
        env = math.exp(-t * 3.2)
        out.append(math.sin(2 * math.pi * f * t) * env)
    write_wav("scan.wav", fade_edges(out))


def make_charge_arm() -> None:
    n = seconds(0.8)
    out = []
    for i in range(n):
        t = i / RATE
        v = 0.0
        for start, freq in ((0.0, 660.0), (0.22, 880.0), (0.44, 660.0)):
            if t >= start:
                dt = t - start
                if dt < 0.12:
                    v += math.sin(2 * math.pi * freq * dt) * math.exp(-dt * 30.0) * 0.8
        out.append(v)
    write_wav("charge_arm.wav", fade_edges(out))


def make_explosion() -> None:
    n = seconds(1.5)
    rng = random.Random(41)
    noise = low_noise(n, rng, 0.9)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.exp(-t * 3.2)
        boom = math.sin(2 * math.pi * (45.0 - 12.0 * t) * t) * math.exp(-t * 4.0)
        out.append(noise[i] * env * 0.9 + boom * 0.8)
    write_wav("explosion.wav", fade_edges(out, 0.005))


def make_pickup() -> None:
    n = seconds(0.18)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.exp(-t * 22.0)
        out.append((math.sin(2 * math.pi * 880.0 * t) + 0.5 * math.sin(2 * math.pi * 1320.0 * t)) * env)
    write_wav("pickup.wav", fade_edges(out, 0.005))


def make_success() -> None:
    n = seconds(1.6)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.exp(-t * 2.2)
        arp = 0.0
        for start, freq in ((0.0, 220.0), (0.18, 277.2), (0.36, 329.6)):
            if t >= start:
                dt = t - start
                arp += math.sin(2 * math.pi * freq * dt) * math.exp(-dt * 3.5)
        out.append(arp * 0.5 + math.sin(2 * math.pi * 110.0 * t) * env * 0.25)
    write_wav("success.wav", fade_edges(out))


def make_click() -> None:
    n = seconds(0.08)
    rng = random.Random(51)
    out = []
    for i in range(n):
        t = i / RATE
        out.append((rng.uniform(-1, 1) * 0.5 + math.sin(2 * math.pi * 1200 * t) * 0.5) * math.exp(-t * 80.0))
    write_wav("ui_click.wav", fade_edges(out, 0.004))


def make_break() -> None:
    n = seconds(0.3)
    rng = random.Random(61)
    out = []
    for i in range(n):
        t = i / RATE
        noise = rng.uniform(-1, 1) * math.exp(-t * 28.0)
        thump = math.sin(2 * math.pi * 70.0 * t) * math.exp(-t * 18.0)
        out.append(noise * 0.6 + thump * 0.5)
    write_wav("break.wav", fade_edges(out, 0.004))


def main() -> None:
    make_ambience()
    make_drill()
    make_furnace()
    make_belt()
    make_scan()
    make_charge_arm()
    make_explosion()
    make_pickup()
    make_success()
    make_click()
    make_break()
    print("audio set complete")


if __name__ == "__main__":
    main()
