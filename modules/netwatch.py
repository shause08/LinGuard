import subprocess
import datetime
from pathlib import Path

BLOCKLIST_PATH = "/opt/linguard/config/blocklist.txt"


def load_blocklist():
    ips = set()
    with open(BLOCKLIST_PATH, "r") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#"):
                ips.add(line)
    return ips


def get_connections():
    result = subprocess.run(
        ["ss", "-tunp"],
        capture_output=True,
        text=True
    )

    return result.stdout.splitlines()


def parse_line(line):
    try:
        parts = line.split()

        dst = parts[4]  # ip:port
        proc = parts[-1]  # users:(("curl",pid=1234,fd=3))

        ip = dst.rsplit(":", 1)[0]

        pid = proc.split("pid=")[1].split(",")[0]
        pname = proc.split('"')[1]

        return ip, pid, pname

    except Exception:
        return None, None, None


def run():
    alerts = []
    blocklist = load_blocklist()
    lines = get_connections()

    for line in lines[1:]:
        ip, pid, pname = parse_line(line)

        if not ip:
            continue

        if ip in blocklist:
            alert = {
                "module": "NetWatch",
                "severity": "HIGH",
                "src_proc": pname,
                "pid": pid,
                "dst_ip": ip,
                "message": "Connection to blocklisted IP"
            }
            alerts.append(alert)

    return alerts
