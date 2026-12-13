#!/bin/bash
# BANKKIM-12: Ansible control node setup (runs once at first boot)
set -euo pipefail

dnf -y update
# ansible-core needs Python 3.11+ on the control node; AL2023's default python3 is 3.9
dnf -y install python3.11 python3.11-pip git

# Install Ansible for ec2-user (not root): least privilege
sudo -u ec2-user python3.11 -m pip install --user ansible-core
sudo -u ec2-user /home/ec2-user/.local/bin/ansible-galaxy collection install community.docker