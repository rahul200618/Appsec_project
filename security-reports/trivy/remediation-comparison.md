# Container Hardening & Trivy Remediation Report (Before vs. After)

- **Application:** Khata — MERN Expense Management System (`version2`)
- **Scanner:** Aqua Trivy (`0.77.0`)
- **Verification Date:** 2026-12-11
- **Hardened Image IDs:**
  - `ems-backend:v1`: `sha256:591c68c14279b639df1b2f0596613755dd0f8b798bfecfe7f6b25a9a5e532dda`
  - `ems-frontend:v1`: `sha256:21f707a8d0d81ead782437d4a62543804e2315ab99f12f669d4ab3e77aeb3e39`

---

## 1. Remediations Implemented

1. **Backend Image & Dependencies (`version2/backend/`)**
   - Multi-stage `Dockerfile`: installed production packages in a builder stage, upgraded Alpine packages (`apk upgrade --no-cache`), removed `/usr/local/lib/node_modules/npm` and `npm`/`npx`/`corepack` binaries from the runtime stage, switched startup to `CMD ["node", "server.js"]`, added a `HEALTHCHECK`, and kept non-root `USER node`.
   - Upgraded `mongoose` to `^9.13.4` and `minimatch` override to `^11.0.10` (`npm audit` → `0` vulnerabilities).

2. **Frontend Image, Nginx & Dependencies (`version2/frontend/`)**
   - Switched runtime base image from `nginx:alpine` (root) to `nginxinc/nginx-unprivileged:alpine` (`USER 101`, port `8080`), upgraded Alpine OS packages (`apk upgrade --no-cache`), updated `nginx.conf` to `listen 8080;`, and added a `HEALTHCHECK` in `Dockerfile`.
   - Upgraded `react-router-dom` (`^7.18.7`), `vite` (`^7.3.8`), `@vitejs/plugin-react` (`^5.2.0`), and `@tailwindcss/vite` / `tailwindcss` (`^4.3.5`) (`npm audit` → `0` vulnerabilities; `vite build` verified).

3. **Container Runtime Hardening (`docker-compose.yml`)**
   - Added `read_only: true` with scoped `tmpfs` mounts (`/tmp` for backend; `/var/cache/nginx`, `/var/run`, `/tmp` with `uid=101,gid=101` for frontend).
   - Added `cap_drop: [ALL]`, `security_opt: [no-new-privileges:true]`, and explicit resource limits (`512m` / `1.0` CPU for backend; `256m` / `0.5` CPU for frontend).

---

## 2. Before vs. After Trivy Scan Comparison

| Scan Target | Before (Baseline) | After (Hardened) | Report Files |
| --- | --- | --- | --- |
| **Backend Image (`ems-backend:v1`)** | **49** (`1` CRITICAL, `32` HIGH, `15` MEDIUM, `1` LOW) | **0** | `backend-before.*` → `backend-after.*` |
| **Frontend Image (`ems-frontend:v1`)** | **33** (`13` HIGH, `11` MEDIUM, `9` LOW) | **0** | `frontend-before.*` → `frontend-after.*` |
| **Filesystem (`package-lock.json`)** | **14** (`2` HIGH, `10` MEDIUM, `2` LOW) | **0** | `filesystem-before.json` → `filesystem-after.json` |
| **Secrets (Source & Image)** | **0** | **0** | `secrets-before.json` / `secrets-after.json`, `backend-secrets-*.json` |
| **Misconfigurations (`trivy config`)** | **3** FAIL (`1` HIGH `DS-0002`, `2` LOW `DS-0026`) | **0** FAIL | `misconfiguration-before.json` → `misconfiguration-after.json` |

---

## 3. Container Runtime Verification (`docker inspect`)

| Control | `khata-backend` (Before → After) | `khata-frontend` (Before → After) |
| --- | --- | --- |
| **Non-root User (`Config.User`)** | `node` → `node` | `root` (empty) → `101` (`nginx`) |
| **Privileged Mode** | `false` → `false` | `false` → `false` |
| **Read-Only Rootfs** | `false` → `true` | `false` → `true` |
| **Memory Limit** | `0` → `536870912` (512 MiB) | `0` → `268435456` (256 MiB) |
| **CPU Limit (`NanoCpus`)** | `0` → `1000000000` (1.0 CPU) | `0` → `500000000` (0.5 CPU) |
| **Linux Capabilities Dropped** | Default → `[ALL]` | Default → `[ALL]` |
| **No New Privileges** | Default → `no-new-privileges:true` | Default → `no-new-privileges:true` |

---

## 4. Functional Smoke Tests

- `http://127.0.0.1:8080/` → `HTTP/1.1 200 OK` (`Server: nginx`, strict CSP and security headers present)
- `http://127.0.0.1:8080/api/health` → `{"status":"ok","service":"mern-ems","database":"Connected"}`
- `http://localhost:5000/api/health` → Connection refused (backend remains unpublished on the host)
