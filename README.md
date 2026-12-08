# Linux Server Hardening & Log Auditing Baseline

## Objective
Audit a misconfigured Ubuntu Server 26.04.1 LTS VM (`balu1234`), detect active network services, SUID privilege escalation vectors, cron persistence, and SSH brute-force attempts, and remediate all findings to a hardened production baseline.

## Before vs. After Hardening Checklist

| Control Area | Audit Command | Before (Vulnerable) | After (Hardened) |
| :--- | :--- | :--- | :--- |
| **Host Firewall** | `sudo ufw status verbose` | `Status: inactive` | `Status: active`; default `deny (incoming)` |
| **SSH Root Login** | `sudo sshd -T \| grep permitrootlogin` | `permitrootlogin yes` | `permitrootlogin no` |
| **SSH Auth** | `sudo sshd -T \| grep passwordauthentication` | `passwordauthentication yes` | `passwordauthentication no` (Ed25519 key-only) |
| **Shadow Permissions** | `ls -l /etc/shadow` | `-rw-r--r--` (`644`) | `-rw-r-----` (`640`, `root:shadow`) |
| **SUID Binaries** | `sudo find / -xdev -perm /6000 -type f` | Unauthorized `/usr/local/bin/backup_find` | Removed unauthorized SUID binary |
| **Cron & Accounts** | `grep -rnEv '^#\|^$' /etc/crontab` | Root cron `/tmp/sys_check.sh` + `devuser` | Cron entry removed; `devuser` deleted |

## Shell One-Liner Guide for Rapid Linux Triage

* **Listening TCP/UDP sockets:** `sudo ss -tulpn | awk 'NR==1 || /LISTEN|UNCONN/'`
* **Top 10 memory processes:** `ps aux --sort=-%mem | head -n 11`
* **Non-standard SUID/SGID binaries:** `sudo find / -xdev \( -perm -4000 -o -perm -2000 \) -type f ! -path "/usr/bin/*" ! -path "/usr/sbin/*" 2>/dev/null`
* **World-writable files:** `sudo find / -xdev -type f -perm -0002 ! -path "/proc/*" ! -path "/sys/*" 2>/dev/null`
* **All user and system crontabs:** `for u in $(cut -f1 -d: /etc/passwd); do sudo crontab -u "$u" -l 2>/dev/null | sed "s/^/[$u] /"; done; grep -rnEv '^#|^$' /etc/crontab /etc/cron.d/`
* **Top SSH brute-force IPs:** `sudo journalctl -u ssh | grep -E "Failed password|authenticating user|Invalid user" | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -nr | head -n 10`
