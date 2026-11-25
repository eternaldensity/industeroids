#!/usr/bin/env python3
"""Run a 4-client / 50-machine soak test. Requires GODOT_BIN."""
import os, subprocess, sys, tempfile, time
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
GODOT = os.environ.get("GODOT_BIN", "/mnt/c/SteamOutside/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe")
try:
    ROOT_WIN = subprocess.check_output(["wslpath", "-w", str(ROOT)], text=True).strip()
except Exception:
    ROOT_WIN = str(ROOT)

def run(script, log):
    cmd = [GODOT, "--headless", "--path", ROOT_WIN, "--script", "res://" + script]
    return subprocess.Popen(cmd, stdout=open(log, "w"), stderr=subprocess.STDOUT)

def main() -> int:
    if not Path(GODOT).exists():
        print("GODOT_BIN not found"); return 2
    tmp = Path(tempfile.mkdtemp())
    host_log = tmp / "host.log"
    host = run("tests/godot/test_soak_host.gd", host_log)
    time.sleep(2)
    clients = []
    client_logs = []
    for i in range(4):
        cl = tmp / ("client%d.log" % i)
        client_logs.append(cl)
        clients.append(run("tests/godot/test_soak_client.gd", cl))
        time.sleep(0.5)
    for c in clients:
        try: c.wait(timeout=40)
        except subprocess.TimeoutExpired: c.kill()
    try: host.wait(timeout=40)
    except subprocess.TimeoutExpired: host.kill()
    host_text = host_log.read_text(errors="replace")
    print(host_text.strip().splitlines()[-1] if host_text.strip() else "NO HOST OUTPUT")
    ok = "SOAK_HOST_OK" in host_text and "clients=4" in host_text
    for cl in client_logs:
        t = cl.read_text(errors="replace")
        line = t.strip().splitlines()[-1] if t.strip() else "NO OUTPUT"
        print(line)
        if "SOAK_CLIENT_OK" not in t:
            ok = False
        if "SCRIPT ERROR" in t or "Parse Error" in t:
            ok = False
    if "SCRIPT ERROR" in host_text or "Parse Error" in host_text:
        ok = False
    print("SOAK_OK" if ok else "SOAK_FAIL")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())