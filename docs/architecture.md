# System Architecture & HTTP Request Flow

## 1. Architecture Overview

```
+-------------------------------------------------------------------+
|                        Client (Browser / curl)                    |
+-------------------------------------------------------------------+
                                  |
                         HTTP (Port 80 / 8080)
                                  v
+-------------------------------------------------------------------+
|               UFW Firewall (Ubuntu Server)                        |
|   Allows: 22/tcp (SSH), 80/tcp (HTTP), 443/tcp (HTTPS),           |
|           8080/tcp (Local Nginx), 127.0.0.1 (Loopback)            |
+-------------------------------------------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|               Nginx Reverse Proxy (Port 8080)                     |
|   Forwards requests to internal app at 127.0.0.1:8000             |
+-------------------------------------------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|         systemd Service: webapp.service (User: webapp)            |
|   Runs: /usr/bin/python3 /opt/webapp/app/app.py                   |
|   Reads: /opt/webapp/config/app.conf & /etc/webapp/webapp.env     |
+-------------------------------------------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|         Health Monitor: /opt/webapp/scripts/health_check.sh       |
|   Checks Disk, Memory, CPU, and /health -> /var/log/webapp/       |
+-------------------------------------------------------------------+
```

```mermaid
flowchart LR
    Client["Client (Browser / curl)"] -->|HTTP :8080| UFW["UFW Firewall"]
    UFW --> Nginx["Nginx Reverse Proxy (:8080)"]
    Nginx -->|proxy_pass 127.0.0.1:8000| App["Python Web App (webapp user)"]
    App --> Config["app.conf & webapp.env"]
    Monitor["health_check.sh"] -->|Checks /health + CPU/RAM/Disk| App
```

### Why This Design?
- **Dedicated `webapp` user:** The app runs without root privileges or a login shell (`/usr/sbin/nologin`). Even if the app had a bug, an attacker cannot gain admin access.
- **Nginx in front of Python:** Nginx handles incoming connections safely, logs requests, and forwards traffic to the Python app running privately on `127.0.0.1:8000` (not exposed directly to the outside).
- **Externalized settings:** Port, host, environment, and app name live in `/etc/webapp/webapp.env` and `/opt/webapp/config/app.conf` instead of being hard-coded in Python.

---

## 2. How an HTTP Request Travels to the App (Simple Explanation)

When you run `curl http://localhost:8080/health`, here is what happens step by step across the network layers:

1. **DNS Resolution (Application Layer):**
   - Your computer needs the IP address for `localhost`.
   - It checks `/etc/hosts` (or a DNS server for domain names) and resolves `localhost` to **`127.0.0.1`** (the local loopback IP).
2. **TCP Connection / 3-Way Handshake (Transport Layer):**
   - `curl` opens a TCP connection to IP `127.0.0.1` on port `8080`:
     - Client sends **SYN** ("Can we talk?")
     - Server (Nginx) replies **SYN-ACK** ("Yes, ready!")
     - Client sends **ACK** ("Great, sending request.")
3. **IP & Link Layer Routing (Network & Data Link Layers):**
   - The OS wraps the TCP data in an IP packet (`Source: 127.0.0.1`, `Destination: 127.0.0.1`).
   - Because it is loopback traffic, the Linux kernel routes it internally without leaving the network card.
4. **Firewall Check:**
   - **UFW** checks the incoming rule for port `8080/tcp` and allows the packet through.
5. **Nginx Reverse Proxy (Application Layer):**
   - Nginx receives `GET /health HTTP/1.1` on port `8080`.
   - Using `proxy_pass http://127.0.0.1:8000`, Nginx opens a local connection to the Python app on port `8000` and forwards the request.
6. **Python Web App & Response:**
   - `app.py` (running as user `webapp`) matches `/health`, builds the JSON response `{"status": "healthy", ...}`, and sends `HTTP/1.1 200 OK` back to Nginx, which returns it to `curl`.
