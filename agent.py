#!/usr/bin/env python3
import time
import logging
import datetime
from modules import netwatch

logging.basicConfig(
    filename="/var/log/LinGuard.log",
    level=logging.INFO,
    format="%(asctime)s %(message)s"
)

logging.info("LinGuard agent started")

while True:
    LOG_FILE = "/opt/linguard/logs/alerts.log"

    def write_alert(alert):
        ts = datetime.datetime.now(datetime.timezone.utc).isoformat()

        line = (
            f"[{ts}] | MODULE={alert['module']} "
            f"| SEVERITY={alert['severity']} "
            f"| PID={alert['pid']} "
            f"| PROC={alert['src_proc']} "
            f"| DST={alert['dst_ip']} "
            f"| MSG={alert['message']}\n"
        )

        with open(LOG_FILE, "a") as f:
            f.write(line)


    def main_loop():
        while True:
            alerts = netwatch.run()

            for alert in alerts:
                write_alert(alert)

            time.sleep(10)


    if __name__ == "__main__":
        main_loop()
