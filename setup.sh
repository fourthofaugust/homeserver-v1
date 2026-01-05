#!/bin/bash
set -e

echo "=== Home Server Setup ==="

# Update system
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install -y curl git apt-transport-https ca-certificates software-properties-common

# Install Docker
if ! command -v docker >/dev/null 2>&1; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# Install Docker Compose
if ! command -v docker-compose >/dev/null 2>&1; then
    echo "Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
        -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# Pull repos if using git
echo "Pulling docker-compose folders..."
for folder in plex immich twingate; do
    if [ -d "$folder" ]; then
        echo "Updating $folder..."
        (cd $folder && git pull || echo "$folder is ready")
    fi
done

# Start all containers
for folder in plex immich twingate; do
    echo "Starting $folder..."
    (cd $folder && docker-compose up -d)
done

echo "=== Setup Complete ==="
