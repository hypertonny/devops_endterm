# STDE202 DevOps 1 Project

A simple Python web application deployed on Ubuntu Linux behind Nginx, secured with SSH key authentication and UFW firewall, monitored with a shell script, and automated with `setup.sh`.

## Scripts & Automation
- `scripts/health_check.sh`: Checks disk, memory, CPU usage, and `/health` HTTP status, logging timestamped results and warnings to `/var/log/webapp/health_check.log`.
- `scripts/setup.sh`: Automates the complete server setup (packages, `webapp` user, permissions, systemd service, Nginx proxy, SSH hardening, and UFW firewall) on a fresh Ubuntu VM.
