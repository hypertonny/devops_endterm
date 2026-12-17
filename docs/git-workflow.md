# Git Workflow & Merge Conflict Resolution

## 1. Branching & Pull Request Strategy
- **`main`**: Always holds working, reviewed code.
- **Feature branches**:
  1. `feature/health-monitoring` — Added `scripts/health_check.sh` and updated `README.md`. Merged via **PR #1**.
  2. `feature/setup-automation` — Added `scripts/setup.sh` and updated `README.md`. Merged via **PR #2**.

## 2. Planned Merge Conflict & How We Resolved It

### Why the Conflict Happened
Both `feature/health-monitoring` and `feature/setup-automation` were branched from the same commit on `main`, and both edited the `## Scripts & Automation` section of `README.md`.

After **PR #1** (`feature/health-monitoring`) was merged into `main`, merging `origin/main` into `feature/setup-automation` produced a conflict:
```text
$ git merge origin/main
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.
```

### Exact Conflict Markers in `README.md`
```markdown
## Scripts & Automation
<<<<<<< HEAD
- `scripts/setup.sh`: Automates the complete server setup (packages, `webapp` user, permissions, systemd service, Nginx proxy, SSH hardening, and UFW firewall) on a fresh Ubuntu VM.
=======
- `scripts/health_check.sh`: Checks disk, memory, CPU usage, and `/health` HTTP status, logging timestamped results and warnings to `/var/log/webapp/health_check.log`.
>>>>>>> origin/main
```

### Resolution
1. Kept **both** bullet points so `README.md` documents both scripts, and removed the `<<<<<<<`, `=======`, `>>>>>>>` markers.
2. Staged and committed the fix:
   ```bash
   git add README.md
   git commit -m "fix: resolve merge conflict in README.md between health-monitoring and setup-automation"
   git push origin feature/setup-automation
   ```
3. Merged **PR #2** cleanly on GitHub.

## 3. Release Tag
After all features and documentation were merged into `main`, we tagged the release:
```bash
git tag -a v1.0 -m "Release v1.0: STDE202 DevOps 1 Project"
git push origin v1.0
```
