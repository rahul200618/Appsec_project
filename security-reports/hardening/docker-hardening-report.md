# A6 — Docker Hardening Assessment & Remediation Report

- **Course / Sprint:** Cybersecurity Sprint 2 – Cloud-Native Security & Container Hardening
- **Artefact:** A6 – Docker Hardening (MERN Employee Management System — `version2`)
- **Application:** Khata — MERN Expense Management System (EMS)
- **Date:** 2026-12-17
- **Docker Engine:** `29.10.1` (Docker Desktop)

---

## 1. Executive Summary

Container runtime hardening controls were implemented and verified on the containerized MERN EMS stack (`docker-compose.yml`, `version2/backend`, and `version2/frontend`).

Comparing the actual baseline containers (`before`) against the hardened containers (`after`):
- **Secrets exposure eliminated:** Migrated `JWT_SECRET` and `MONGO_URI` out of `.env` environment variables (which were directly visible in `docker inspect` `.Config.Env`) into file-based Docker Compose `secrets:` mounted at `/run/secrets/*`.
- **Network isolation enforced:** Replaced the single default bridge network (`appsec_project_default`) with segmented networks: `appsec_project_frontend-net` and `appsec_project_database-net` (`Internal=true`).
- **Process & `tmpfs` restrictions added:** Enforced `pids_limit: 100` on application containers and `rw,noexec,nosuid` flags on `/tmp` (and Nginx runtime `tmpfs` mounts), alongside tightened `mem_limit` and `cpus` quotas.
- **Database isolated:** Added an internal `mongo:7` service (`khata-mongo`) on `database-net` using `MONGO_INITDB_ROOT_PASSWORD_FILE: /run/secrets/mongo_password` with no host port published (`27017/tcp` internal only).

All three containers (`khata-mongo`, `khata-backend`, `khata-frontend`) reached **healthy** status, and end-to-end connectivity through Nginx (`http://127.0.0.1:8080/api/health`) returned `{"status":"ok","service":"mern-ems","database":"Connected"}`.

---

## 2. Architecture Overview

```mermaid
flowchart LR
    Browser["Browser (127.0.0.1:8080)"] --> FE["khata-frontend (nginx-unprivileged, UID 101)"]
    subgraph FrontendNet["appsec_project_frontend-net (Internal=false)"]
        FE -->|"/api/ -> http://backend:5000"| BE["khata-backend (node, UID 1000)"]
    end
    subgraph DatabaseNet["appsec_project_database-net (Internal=true)"]
        BE -->|"mongodb://.../ems"| DB["khata-mongo (mongo:7, 27017 internal)"]
    end
    Secrets["./secrets/*.txt (/run/secrets/*)"] -.-> BE
    Secrets -.-> DB
```

---

## 3. Files Modified & Created

| Path | Change |
|---|---|
| `version2/backend/config/secrets.js` | Added `readSecret(name, envVar)` to read `/run/secrets/<name>` with an environment-variable fallback for non-Docker CI/local runs |
| `version2/backend/config/db.js` | Updated `connectDB()` to read `mongo_uri` via `readSecret`, restrict `dns.setServers` to `mongodb+srv://` URIs, and retry up to 5 times (3s interval) during MongoDB startup |
| `version2/backend/middleware/auth.js` | Updated JWT secret loading to use `readSecret("jwt_secret", "JWT_SECRET")` |
| `docker-compose.yml` | Added `frontend-net`, `database-net` (`internal: true`), `mongo:7` service with healthcheck, `secrets:` definitions, `user: "1000:1000"`, `pids_limit: 100`, tightened `mem_limit`/`cpus`, and `noexec,nosuid` `tmpfs` options |
| `.gitignore` | Added `secrets/` so local secret files are never committed to Git |
| `version2/backend/.dockerignore` | Added `security-reports/` (alongside existing `secrets/`, `.env`, `.env.*`) |
| `version2/frontend/.dockerignore` | Added `secrets/`, `security-reports/`, `coverage` |
| `secrets/` | Generated local runtime secret files (`jwt_secret.txt`, `mongo_password.txt`, `mongo_uri.txt`; excluded from Git and Docker images) |

---

## 4. Before vs. After Hardening Comparison

Baseline values were verified directly from the pre-hardening containers (`security-reports/hardening/before/`) rather than assumed.

| Security Control | Baseline (`before`) | Hardened (`after`) | Verification Method |
|---|---|---|---|
| **Backend user** | `node` (UID `1000`) | `1000:1000` (`node`, UID `1000`) | `docker inspect` & `whoami` / `id` |
| **Frontend user** | `101` (`nginx`, UID `101`) | `101` (`nginx`, UID `101`) | `docker inspect` & `id` |
| **Privileged mode** | `false` | `false` (all 3 containers) | `docker inspect` |
| **Linux capabilities** | `CapDrop=[ALL]`, `CapEff=0000000000000000` | `CapDrop=[ALL]`, `CapEff=0000000000000000` | `/proc/1/status` |
| **Privilege escalation** | `no-new-privileges:true` (`NoNewPrivs=1`) | `no-new-privileges:true` on `frontend`, `backend`, and `mongo` | `docker inspect` & `/proc/1/status` |
| **Root filesystem** | `ReadonlyRootfs=true` (`frontend`, `backend`) | `ReadonlyRootfs=true` (`frontend`, `backend`) + `tmpfs` (`rw,noexec,nosuid,size=64m`) | Write test to `/app/test.txt` vs `/tmp/test.txt` |
| **Memory limit** | `512m` (`backend`), `256m` (`frontend`) | `256m` (`backend`), `128m` (`frontend`), `768m` (`mongo`) | `docker inspect` |
| **CPU limit** | `1.0` (`backend`), `0.5` (`frontend`) | `0.5` (`backend`), `0.25` (`frontend`), `0.75` (`mongo`) | `docker inspect` |
| **PIDs limit** | `<no value>` (unlimited) | `100` (`backend`, `frontend`) | `docker inspect` |
| **Network segmentation** | Single `appsec_project_default` | `frontend-net` (`Internal=false`) + `database-net` (`Internal=true`) | `docker network inspect` & `ping` test |
| **Secrets delivery** | `.env` `env_file` (`JWT_SECRET` & `MONGO_URI` exposed in `docker inspect` `.Config.Env`) | Docker Compose `secrets:` (`/run/secrets/*`); zero secret env vars in `docker inspect` | `/run/secrets` & `process.env` check |
| **Published ports** | `frontend`: `127.0.0.1:8080->8080`, `backend`: internal | `frontend`: `127.0.0.1:8080->8080`, `backend`: `5000` internal, `mongo`: `27017` internal | `docker compose ps` |

*(Note: `khata-mongo` intentionally retains a writable `/data/db` volume and default entrypoint permissions required by the official `mongo:7` image, while still enforcing `no-new-privileges:true`, resource limits, and `database-net` `internal: true` isolation. Also, sensitive values in `security-reports/hardening/before/backend-inspect.json` were redacted as `[REDACTED_BEFORE_BASELINE]`.)*

---

## 5. Observed Verification Output

### 5.1 Container Status & Published Ports (`docker compose ps`)
- `khata-backend` (`ems-backend:v1`): `Up (healthy)`, `5000/tcp` (internal only)
- `khata-frontend` (`ems-frontend:v1`): `Up (healthy)`, `127.0.0.1:8080->8080/tcp` (localhost only)
- `khata-mongo` (`mongo:7`): `Up (healthy)`, `27017/tcp` (internal only)

### 5.2 Non-Root User, Capabilities & `NoNewPrivs`
- `docker compose exec backend whoami` → `node`
- `docker compose exec backend id` → `uid=1000(node) gid=1000(node) groups=1000(node)`
- `docker compose exec backend cat /proc/1/status | Select-String "CapEff|NoNewPrivs"` →
  - `CapEff: 0000000000000000`
  - `NoNewPrivs: 1`
- `docker compose exec frontend id` → `uid=101(nginx) gid=101(nginx) groups=101(nginx)`
- `docker compose exec frontend cat /proc/1/status | Select-String "CapEff|NoNewPrivs"` →
  - `CapEff: 0000000000000000`
  - `NoNewPrivs: 1`

### 5.3 Read-Only Root Filesystem & Controlled `tmpfs`
- `docker compose exec backend sh -c "echo test > /app/test.txt"` → failed (`can't create /app/test.txt: Read-only file system`)
- `docker compose exec backend sh -c "echo test > /tmp/test.txt && cat /tmp/test.txt && rm /tmp/test.txt"` → succeeded (`test`)

### 5.4 Runtime Secrets (No Environment Variable Leak)
- `docker compose exec backend ls -1 /run/secrets` → `jwt_secret`, `mongo_uri`
- `docker compose exec backend node -e "console.log('JWT_ENV=' + !!process.env.JWT_SECRET + ' MONGO_ENV=' + !!process.env.MONGO_URI)"` → `JWT_ENV=false MONGO_ENV=false`
- `after/backend-inspect.json` `.Config.Env` contains zero `JWT_SECRET` or `MONGO_URI` entries (whereas `before/backend-inspect.json` contained both).

### 5.5 Network Isolation & Application Health
- `docker compose exec frontend ping -c 2 backend` → `2 packets transmitted, 2 received, 0% packet loss` (allowed over `appsec_project_frontend-net`)
- `docker compose exec frontend ping -c 2 mongo` → failed (`ping: bad address 'mongo'`, confirming `khata-mongo` is isolated on `appsec_project_database-net`)
- `Invoke-RestMethod -Uri "http://127.0.0.1:8080/api/health"` → `{"status":"ok","service":"mern-ems","database":"Connected"}`

---

## 6. Evidence Artefacts

- **Before Hardening:**
  - `security-reports/hardening/before/backend-inspect.json` (`.Config.Env` secrets redacted)
  - `security-reports/hardening/before/frontend-inspect.json`
- **After Hardening:**
  - `security-reports/hardening/after/backend-inspect.json`
  - `security-reports/hardening/after/frontend-inspect.json`
  - `security-reports/hardening/after/mongo-inspect.json`
  - `security-reports/hardening/after/networks-inspect.json`
