#!/bin/bash
# Hardens SSH, UFW firewall, file permissions, and removes rogue persistence

# 1. Harden SSH
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sudo sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null
grep -q "^MaxAuthTries" /etc/ssh/sshd_config || echo "MaxAuthTries 3" | sudo tee -a /etc/ssh/sshd_config
grep -q "^AllowUsers" /etc/ssh/sshd_config || echo "AllowUsers balu1234" | sudo tee -a /etc/ssh/sshd_config
sudo sshd -t && sudo systemctl restart ssh

# 2. Configure UFW Firewall
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw --force enable

# 3. Fix Permissions and Remove Rogue Artifacts
sudo chown root:shadow /etc/shadow && sudo chmod 640 /etc/shadow
sudo rm -f /usr/local/bin/backup_find /tmp/sys_check.sh /tmp/cron.log
sudo sed -i '/sys_check.sh/d' /etc/crontab
sudo userdel -r devuser 2>/dev/null
