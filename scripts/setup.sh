#!/bin/bash
# Automated Server Setup Script for STDE202 DevOps Project
# Reproduces the full server setup on a fresh Ubuntu VM.
# Run as root: sudo bash scripts/setup.sh

set -e

# Make sure the script is run as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script as root (for example: sudo bash scripts/setup.sh)"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== Step 1: Install required packages ==="
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nginx ufw openssh-server python3 curl dnsutils iputils-ping

echo "=== Step 2: Create dedicated service user 'webapp' ==="
if ! id webapp >/dev/null 2>&1; then
    useradd --system --no-create-home --shell /usr/sbin/nologin webapp
fi

echo "=== Step 3: Create project directories ==="
mkdir -p /opt/webapp/app /opt/webapp/config /opt/webapp/scripts /opt/webapp/logs
mkdir -p /etc/webapp /var/log/webapp

echo "=== Step 4: Copy application, config, and script files ==="
cp "$PROJECT_DIR/app/app.py" /opt/webapp/app/app.py
cp "$PROJECT_DIR/configs/app.conf" /opt/webapp/config/app.conf
if [ ! -f /etc/webapp/webapp.env ]; then
    cp "$PROJECT_DIR/configs/webapp.env.example" /etc/webapp/webapp.env
fi
cp "$PROJECT_DIR/scripts/health_check.sh" /opt/webapp/scripts/health_check.sh
cp "$PROJECT_DIR/configs/webapp.service" /etc/systemd/system/webapp.service
cp "$PROJECT_DIR/configs/nginx-webapp.conf" /etc/nginx/sites-available/webapp
cp "$PROJECT_DIR/configs/99-ssh-hardening.conf" /etc/ssh/sshd_config.d/99-hardening.conf

echo "=== Step 5: Set safe file ownership and permissions ==="
chown -R webapp:webapp /opt/webapp /var/log/webapp
chmod 750 /opt/webapp /opt/webapp/app /opt/webapp/config /opt/webapp/scripts /opt/webapp/logs /var/log/webapp
chmod 644 /opt/webapp/app/app.py
chmod 640 /opt/webapp/config/app.conf
chmod 750 /opt/webapp/scripts/health_check.sh
chown root:webapp /etc/webapp/webapp.env
chmod 640 /etc/webapp/webapp.env
chmod 644 /etc/ssh/sshd_config.d/99-hardening.conf

echo "=== Step 6: Enable and start webapp service & Nginx ==="
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default

systemctl daemon-reload
systemctl enable webapp
systemctl restart webapp

nginx -t
systemctl enable nginx
systemctl restart nginx

echo "=== Step 7: Harden SSH and configure UFW firewall ==="
sshd -t
systemctl restart ssh

ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'Allow SSH'
ufw allow 80/tcp comment 'Allow HTTP'
ufw allow 443/tcp comment 'Allow HTTPS'
ufw allow 8080/tcp comment 'Allow Nginx HTTP-alt'
ufw allow from 127.0.0.1 to any comment 'Allow local loopback'
ufw --force enable

echo "=== Step 8: Verify deployment ==="
curl -i -s http://127.0.0.1:8080/health
echo ""
echo "Setup complete!"
