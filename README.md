# Khata — MERN Expense Management System (AppSec & DevSecOps)

Containerized MERN Expense Management System (`version2`) with Nginx reverse proxy, private backend networking, DevSecOps security pipelines, and Trivy container vulnerability baseline reports.

## Architecture (Example 14)

- **Frontend (`ems-frontend:v1`)**: Multi-stage React + Vite build served by `nginx:alpine` on `http://localhost:8080` (`127.0.0.1:8080:80`).
- **Reverse Proxy**: Nginx serves static assets and proxies `/api/*` requests internally to `http://backend:5000`.
- **Backend (`ems-backend:v1`)**: Node.js 22 + Express + Mongoose API running as non-root `node` user on internal port `5000` (`expose: ["5000"]`, not published to the host).
- **Database**: MongoDB Atlas configured via runtime `version2/backend/.env` (`env_file`, excluded from Git and Docker images).

## Run with Docker Compose

1. Create `version2/backend/.env` from `version2/backend/.env.example` with your `MONGO_URI` and `JWT_SECRET`.
2. Ensure Docker Desktop is running, then from the repository root run:

```powershell
docker compose up -d --build
docker compose ps
```

3. Open `http://localhost:8080` in your browser.
4. Stop containers:

```powershell
docker compose down
```

## Security & Assessment Artefacts

- **Sprint 1 (SAST, Secret Detection, DAST)**: `.github/workflows/security.yml`, `semgrep-rules/`, `trufflehog-rules/`, `zap-rules/`, `reports/`
- **Sprint 2 — A1 (MERN Dockerization)**: `docker-compose.yml`, `version2/backend/Dockerfile`, `version2/frontend/Dockerfile`, `version2/frontend/nginx.conf`
- **Sprint 2 — A2 (Trivy Vulnerability Assessment)**: `security-reports/trivy/` and `security-reports/trivy/vulnerability-assessment.md`
- **Sprint 2 — A3 (Terraform IaC Baseline)**: `infrastructure/terraform/` and `security-reports/terraform/iac-report.md`
