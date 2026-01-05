#!/bin/bash
set -e

# ---------------- Config ----------------
USERNAME=serveruser
USER_HOME=/home/$USERNAME
MEDIA_DIR=/srv/media
DOCKER_DIR=/srv/docker
REPO_DIR=$USER_HOME/repos/home-server-iac
GIT_REPO=https://github.com/yourusername/home-server-iac.git
SSH_KEY=""  # optional: paste public key here for passwordless login
# ---------------------------------------

echo "=== 1. Creating dedicated user: $USERNAME ==="
if ! id "$USERNAME" >/dev/null 2>&1; then
    sudo adduser --gecos "" $USERNAME
fi
sudo usermod -aG sudo,docker $USERNAME

echo "=== 2. Creating directories ==="
sudo mkdir -p $MEDIA_DIR
sudo mkdir -p $DOCKER_DIR
sudo mkdir -p $(dirname $REPO_DIR)
sudo chown -R $USERNAME:$USERNAME $MEDIA_DIR $DOCKER_DIR $(dirname $REPO_DIR)

echo "=== 3. Installing system dependencies ==="
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git apt-transport-https ca-certificates software-properties-common samba openssh-server

echo "=== 4. Installing Docker & Docker Compose ==="
if ! command -v docker >/dev/null 2>&1; then
    curl -fsSL https://get.docker.com | sh
fi
if ! command -v docker-compose >/dev/null 2>&1; then
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
        -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi
sudo systemctl enable docker

echo "=== 5. SSH access setup ==="
sudo systemctl enable --now ssh
if [ ! -z "$SSH_KEY" ]; then
    sudo -u $USERNAME mkdir -p $USER_HOME/.ssh
    echo "$SSH_KEY" | sudo tee -a $USER_HOME/.ssh/authorized_keys
    sudo chmod 700 $USER_HOME/.ssh
    sudo chmod 600 $USER_HOME/.ssh/authorized_keys
fi

echo "=== 6. Cloning IaC repository ==="
if [ ! -d "$REPO_DIR" ]; then
    sudo -u $USERNAME git clone $GIT_REPO $REPO_DIR
else
    echo "Repository already exists, pulling latest changes..."
    sudo -u $USERNAME git -C $REPO_DIR pull
fi

echo "=== 7. Installing system services ==="
sudo apt install -y cockpit cockpit-docker
sudo systemctl enable --now cockpit

echo "=== 8. Samba basic setup ==="
sudo tee -a /etc/samba/smb.conf > /dev/null <<EOL

[Media]
   path = $MEDIA_DIR
   browseable = yes
   writable = yes
   valid users = $USERNAME
   read only = no
   guest ok = no
EOL

# Samba password prompt
sudo smbpasswd -a $USERNAME
sudo systemctl restart smbd nmbd || sudo systemctl restart smbd

echo "=== Initial server setup complete ==="
echo "SSH as: ssh $USERNAME@<server-ip>"
echo "Cockpit: https://<server-ip>:9090"
echo "Media folder: $MEDIA_DIR"
echo "Docker config folder: $DOCKER_DIR"
echo "Repo cloned at: $REPO_DIR"
echo "You can now run Docker Compose scripts as $USERNAME."
