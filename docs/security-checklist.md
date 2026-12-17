# Security Verification Checklist

- [x] Dedicated non-login service user `webapp` (`/usr/sbin/nologin`)
- [x] Least-privilege permissions (`750` on `/opt/webapp/*`, `640` on `app.conf` and `webapp.env`)
- [x] SSH key-only login (`PubkeyAuthentication yes`, `PasswordAuthentication no`, `PermitRootLogin no`)
- [x] UFW firewall active with default deny incoming (`22/tcp`, `80/tcp`, `443/tcp`, `8080/tcp`, `127.0.0.1`)
- [x] Python app bound to `127.0.0.1:8000` only (not exposed publicly)
