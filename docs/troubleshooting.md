# Troubleshooting Write-Up

## Case 1: Deliberate Breakage — Stopping the Application Service

### 1. What We Broke
We deliberately stopped the backend Python service while keeping Nginx running:
```bash
sudo systemctl stop webapp
```

### 2. Symptom Observed
When checking the app through Nginx:
```bash
$ curl -i -s http://localhost:8080/health | head -n 6
HTTP/1.1 504 Gateway Time-out
Server: nginx/1.24.0 (Ubuntu)
Date: Thu, 17 Dec 2026 14:38:38 GMT
Content-Type: text/html
Content-Length: 176
Connection: keep-alive
```
Nginx was up and responding, but it could not reach the Python backend.

### 3. Diagnosis Steps
1. **Check the service status:**
   ```bash
   $ systemctl status webapp --no-pager | head -n 5
   ○ webapp.service - STDE202 Simple Python Web Application
        Loaded: loaded (/etc/systemd/system/webapp.service; enabled; preset: enabled)
        Active: inactive (dead) since Thu 2026-12-17 06:37:38 PST; 1min 0s ago
   ```
   This showed `webapp.service` was `inactive (dead)`.

2. **Check listening ports with `ss`:**
   ```bash
   $ ss -tulpn | grep ':8000 '
   Nothing listening on port 8000
   ```
   Port `8000` had no process listening on it.

3. **Check Nginx error logs:**
   ```bash
   $ tail -n 1 /var/log/nginx/error.log
   2026/12/17 06:38:38 [error] 1244868#1244868: *19 upstream timed out (110: Connection timed out) while connecting to upstream, client: 127.0.0.1, server: localhost, request: "GET /health HTTP/1.1", upstream: "http://127.0.0.1:8000/health", host: "localhost:8080"
   ```

### 4. Root Cause
`webapp.service` was stopped, so nothing was listening on `127.0.0.1:8000` to answer Nginx's `proxy_pass` requests.

### 5. Fix & Verification
We restarted the service and verified `/health`:
```bash
$ sudo systemctl start webapp
$ curl -i -s http://localhost:8080/health
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Content-Type: application/json
Content-Length: 91

{
  "status": "healthy",
  "app": "STDE202 DevOps Web App",
  "environment": "production"
}
```

---

## Case 2: Real Local Issue — UFW Blocking Loopback Upstream in WSL2

### Symptom
Right after enabling `ufw` with `default deny incoming`, Nginx returned `504 Gateway Time-out` even though `webapp.service` was running on `127.0.0.1:8000`.

### Diagnosis
Testing with `ufw disable` immediately restored `200 OK`, proving `ufw` was dropping the internal `127.0.0.1` connection from Nginx to port `8000` in WSL2.

### Fix
Added an explicit loopback rule in UFW:
```bash
sudo ufw allow from 127.0.0.1 to any
sudo ufw reload
```
After this, `curl -i http://127.0.0.1:8080/health` returned `200 OK` immediately with UFW active.
