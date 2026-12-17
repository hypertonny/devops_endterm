# STDE202 DevOps 1 Project

A simple Python web application deployed on Ubuntu Linux behind Nginx, secured with SSH key authentication and UFW firewall, monitored with a shell script, and automated with `setup.sh`.

## Scripts & Automation
- `scripts/setup.sh`: Automates the complete server setup (packages, `webapp` user, permissions, systemd service, Nginx proxy, SSH hardening, and UFW firewall) on a fresh Ubuntu VM.
