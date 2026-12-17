# STDE202 DevOps 1 Project

A simple Python web application deployed on Ubuntu Linux behind Nginx, secured with SSH key authentication and UFW firewall, monitored with a shell script, and automated with `setup.sh`.

## Scripts & Automation
- `scripts/health_check.sh`: Checks disk, memory, CPU usage, and `/health` HTTP status, logging timestamped results and warnings to `/var/log/webapp/health_check.log`.
