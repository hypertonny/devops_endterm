# STDE202 DevOps 1 Project — Web App Deployment & Automation

A complete, beginner-friendly DevOps setup for deploying a Python web application on Ubuntu Linux behind an Nginx reverse proxy, secured with SSH key authentication and UFW firewall, monitored by a shell script, and automated with `setup.sh`.

---

## Purpose
This project demonstrates end-to-end Linux server administration and DevOps practices for **STDE202 (DevOps 1)**:
- Dedicated non-login service user (`webapp`) and least-privilege file permissions
- Background process management via `systemd`
- Externalized configuration via config file (`app.conf`) and environment variables (`webapp.env`)
- Nginx reverse proxy
- SSH hardening (key login only) and UFW firewall
- Automated health monitoring (`health_check.sh`) and reproducible server setup (`setup.sh`)
- Clean Git workflow with feature branches, Pull Requests, merge conflict resolution, and `v1.0` tag

---

## Architecture
```text
Client (curl / Browser)
   │
   ▼  HTTP (:8080)
UFW Firewall (allows 22, 80, 443, 8080)
   │
   ▼
Nginx Reverse Proxy (:8080)
   │
   ▼  proxy_pass 127.0.0.1:8000
Python Web App (webapp.service, running as user 'webapp')
   ├── /opt/webapp/config/app.conf
   └── /etc/webapp/webapp.env
```
> **Note on Port 8080:** Standard HTTP uses port `80`. On the local WSL2 test machine, port `80` was already occupied by a Docker proxy, so Nginx was configured on port `8080` (`configs/nginx-webapp.conf`).

See [docs/architecture.md](docs/architecture.md) for the full diagram and HTTP request walkthrough.

---

## Repository Structure
```text
.
├── app/
│   └── app.py                    # Simple Python web app (/ and /health)
├── configs/
│   ├── 99-ssh-hardening.conf     # Disables SSH password & root login
│   ├── app.conf                  # Application settings (INI format)
│   ├── nginx-webapp.conf         # Nginx reverse proxy config
│   ├── webapp.env.example        # Environment variables template
│   └── webapp.service            # systemd unit file
├── docs/
│   ├── architecture.md           # Architecture & HTTP request journey
│   ├── git-workflow.md           # Branches, PRs, and merge conflict log
│   ├── troubleshooting.md        # Deliberate breakage & fix write-up
│   └── STDE202_DevOps_Project_Report.docx
├── scripts/
│   ├── health_check.sh           # Disk, Memory, CPU, and /health monitor
│   └── setup.sh                  # Full server setup automation script
├── .gitattributes
├── .gitignore
└── README.md
```

---

## Setup Steps (Fresh Ubuntu VM)

1. **Clone the repository:**
   ```bash
   git clone https://github.com/hypertonny/devops_endterm.git
   cd devops_endterm
   ```

2. **Run the automated setup script as root:**
   ```bash
   sudo bash scripts/setup.sh
   ```
   This installs Nginx, UFW, OpenSSH, and network tools; creates the `webapp` user; sets permissions; configures `systemd` and Nginx; hardens SSH; and enables the firewall.

3. **Verify the deployment:**
   ```bash
   curl -i http://localhost:8080/
   curl -i http://localhost:8080/health
   sudo systemctl status webapp
   sudo ufw status verbose
   ```

---

## Scripts & Automation
- `scripts/health_check.sh`: Checks disk, memory, CPU usage, and `/health` HTTP status, logging timestamped results and warnings to `/var/log/webapp/health_check.log`.
- `scripts/setup.sh`: Automates the complete server setup (packages, `webapp` user, permissions, systemd service, Nginx proxy, SSH hardening, and UFW firewall) on a fresh Ubuntu VM.

## Operational Notes
- Scheduled Monitoring: Copy `configs/webapp-cron.example` to `/etc/cron.d/webapp-health` to run `health_check.sh` every 5 minutes.
- Security Checklist: See [docs/security-checklist.md](docs/security-checklist.md) to verify SSH, UFW, and file permissions.

---

## Documentation
- [Architecture & HTTP Request Flow](docs/architecture.md)
- [Troubleshooting Write-Up](docs/troubleshooting.md)
- [Git Workflow & Merge Conflict Resolution](docs/git-workflow.md)
