#!/usr/bin/env python3
"""Run the checked-in two-process co-op smoke test.

Usage:
    GODOT_BIN="/path/to/godot" python3 tools/coop_smoke.py

Requires a Godot 4.7+ binary. Exits 0 on success.
"""
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = os.environ.get("GODOT_BIN", "/mnt/c/SteamOutside/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe")
try:
    ROOT_WIN = subprocess.check_output(["wslpath", "-w", str(ROOT)], text=True).strip()
except Exception:
    ROOT_WIN = str(ROOT)
PORT = 7837
TIMEOUT = 40

def run(script, log_path, extra=None):
    cmd = [GODOT, "--headless", "--path", ROOT_WIN, "--script", "res://" + script]
    if extra:
        cmd += extra
    return subprocess.Popen(cmd, stdout=open(log_path, "w"), stderr=subprocess.STDOUT)

def main() -> int:
    if not Path(GODOT).exists():
        print("GODOT_BIN not found: " + GODOT)
        return 2
    tmp = Path(tempfile.mkdtemp())
    host_log = tmp / "host.log"
    client_log = tmp / "client.log"
    host = run("tests/godot/test_coop_host.gd", host_log)
    time.sleep(3)
    client = run("tests/godot/test_coop_client.gd", client_log)
    try:
        client.wait(timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        client.kill()
    try:
        host.wait(timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        host.kill()

    host_text = host_log.read_text(errors="replace")
    client_text = client_log.read_text(errors="replace")
    ok = True
    for token, text, name in [("COOP_HOST_OK", host_text, "host"), ("COOP_CLIENT_OK", client_text, "client")]:
        if token not in text:
            ok = False
            print("MISSING " + token + " in " + name)
    for text, name in [(host_text, "host"), (client_text, "client")]:
        if "SCRIPT ERROR" in text or "Parse Error" in text or "Invalid call" in text:
            ok = False
            print("ERRORS in " + name + ":")
            for line in text.splitlines():
                if "ERROR" in line or "Parse" in line or "Invalid" in line:
                    print("  " + line)
    print("host log: " + str(host_log))
    print("client log: " + str(client_log))
    if ok:
        print("COOP_SMOKE_OK")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())