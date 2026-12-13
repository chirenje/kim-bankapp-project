#!/bin/bash
# BANKKIM-11: bastion hardening (runs once at first boot)
set -euo pipefail

# Patch the OS
dnf -y update

# SSH hardening. Named 00-* so it's read FIRST: in sshd, the first value found wins
cat > /etc/ssh/sshd_config.d/00-bastion-hardening.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AllowAgentForwarding no
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
LogLevel VERBOSE
EOF

# Check the config is valid before restarting (a broken config = locked out)
sshd -t && systemctl restart sshd