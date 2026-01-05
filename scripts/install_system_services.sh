#!/bin/bash
set -e

echo "=== Installing Cockpit and system services ==="
sudo apt update
sudo apt install -y cockpit cockpit-docker

# Enable Cockpit service
sudo systemctl enable --now cockpit

echo "=== Cockpit installed ==="
echo "Access via https://$(hostname -I | awk '{print $1}'):9090"
