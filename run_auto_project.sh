#!/bin/bash
set -e

TARGET_IP="${1:-192.168.33.9}"
TARGER_IP="${2:-10.167.74.253}"
USER="balu1234"
KEY="$HOME/.ssh/lab_key"
BASE_DIR="$HOME/linux-server-hardening-baseline"

echo "[1/5] Uploading hardening and audit scripts to Ubuntu ($TARGET_IP)..."
ssh -i "$KEY" -o StrictHostKeyChecking=no "${USER}@${TARGET_IP}" "mkdir -p ~/scripts"
scp -i "$KEY" -o StrictHostKeyChecking=no "$BASE_DIR/scripts/"*.sh "${USER}@${TARGET_IP}:~/scripts/"
ssh -i "$KEY" "${USER}@${TARGET_IP}" "chmod +x ~/scripts/*.sh"

echo "[2/5] Running BEFORE hardening audit on Ubuntu..."
ssh -i "$KEY" "${USER}@${TARGET_IP}" "~/scripts/audit_baseline.sh" > "$BASE_DIR/evidence/before_audit.txt"

echo "[3/5] Simulating 10 SSH brute-force attempts from Kali..."
for i in {1..10}; do
    ssh -o BatchMode=yes -o ConnectTimeout=2 -o StrictHostKeyChecking=no "devuser@${TARGET_IP}" 2>/dev/null || true
done

echo "[4/5] Executing automated server hardening on Ubuntu..."
ssh -i "$KEY" "${USER}@${TARGET_IP}" "~/scripts/harden_server.sh"

echo "[5/5] Running AFTER hardening audit and saving evidence..."
ssh -i "$KEY" "${USER}@${TARGET_IP}" "~/scripts/audit_baseline.sh" > "$BASE_DIR/evidence/after_audit.txt"

echo "[+] Automation complete! Updated evidence saved in $BASE_DIR/evidence/"
