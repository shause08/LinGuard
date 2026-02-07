#!/usr/bin/env python3
import time
import logging

logging.basicConfig(
    filename="/var/log/LinGuard.log",
    level=logging.INFO,
    format="%(asctime)s %(message)s"
)

logging.info("LinGuard agent started")

while True:
    logging.info("LinGuard alive")
    time.sleep(30)
