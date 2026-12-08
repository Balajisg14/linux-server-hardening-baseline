#!/bin/bash
# Generates a system security baseline audit report

echo "=== [1] UFW FIREWALL ==="
sudo ufw status verbose
echo "=== [2] SSH EFFECTIVE CONFIG ==="
sudo sshd -T | grep -E "^(permitrootlogin|passwordauthentication|maxauthtries|allowusers)"
echo "=== [3] NON-STANDARD SUID/SGID BINARIES ==="
sudo find / -xdev -perm /6000 -type f ! -path "/usr/bin/*" ! -path "/usr/sbin/*" 2>/dev/null
echo "=== [4] CRON & SHADOW PERMISSIONS ==="
grep -rnEv '^#|^$' /etc/crontab /etc/cron.d/
ls -l /etc/shadow
echo "=== [5] TOP FAILED SSH IPs ==="
sudo journalctl -u ssh | grep -E "Failed password|authenticating user|Invalid user" \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -nr
