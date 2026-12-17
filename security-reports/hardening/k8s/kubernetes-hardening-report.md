# A6 — Kubernetes Hardening Report (Examples 14 & 15)

- **Project:** Khata — MERN Expense Management System (`version2`)
- **Cluster:** Docker Desktop Kubernetes (`v1.36.1`, context: `docker-desktop`)
- **Namespace:** `ems-lab` (`pod-security.kubernetes.io/enforce=restricted`)
- **Date:** 2026-12-17

---

## 1. Summary of Implemented Artefacts

| Submission Item | File(s) | Key Security Configuration |
|---|---|---|
| Hardened Docker images | `version2/backend/Dockerfile`, `version2/frontend/Dockerfile` | Non-root `node` (`1000`) and `nginx-unprivileged` (`101`), multi-stage builds (`ems-backend:hardened`, `ems-frontend:hardened`) |
| Kubernetes Deployments & Services | `k8s/backend.yaml`, `k8s/frontend.yaml` | `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `capabilities.drop: [ALL]`, `seccompProfile: RuntimeDefault`, `automountServiceAccountToken: false`, CPU/memory `requests` & `limits`, `/run/secrets` secret mount, `emptyDir` writable mounts |
| Kubernetes RBAC | `k8s/rbac.yaml` | `ServiceAccount/student-viewer`, read-only `Role/pod-reader` (`get`, `list`, `watch` on `pods`), `RoleBinding/student-viewer-binding` |
| Network Isolation | `k8s/network-policy.yaml` | `NetworkPolicy/restrict-backend` restricting `app: ems-backend` port `5000` ingress to `app: ems-frontend` Pods |
| Secrets | `ems-secrets` (Kubernetes `Secret` in `ems-lab`) | Created from `mongo_uri` (Atlas) and `secrets/jwt_secret.txt`; excluded from Git and YAML manifests |

---

## 2. Before-and-After Hardening Comparison

| Security Control | Before (Example 14 Baseline) | After (Example 15 Hardened) |
|---|---|---|
| **Pod / Container User** | Image default (`1000` / `101`), not enforced by K8s | Enforced `runAsNonRoot: true`, `runAsUser: 1000` (`backend`), `101` (`frontend`) |
| **ServiceAccount Token Mount** | Default auto-mounted (`/var/run/secrets/kubernetes.io/serviceaccount` collided with `/run/secrets` on Alpine) | `automountServiceAccountToken: false` (eliminated token exposure & resolved mount collision) |
| **Privilege Escalation** | Not restricted in Pod spec | `allowPrivilegeEscalation: false` |
| **Linux Capabilities** | Default container capabilities | `capabilities: { drop: ["ALL"] }`, `CapEff: 0000000000000000` |
| **Seccomp Profile** | Unconfined / default | `seccompProfile: { type: RuntimeDefault }` |
| **Root Filesystem** | Writable | `readOnlyRootFilesystem: true` + bounded `emptyDir` (`/tmp` 64Mi; `/var/cache/nginx`, `/var/run`, `/tmp` on frontend) |
| **CPU & Memory Limits** | Unbounded (`BestEffort` QoS) | `backend`: `100m/128Mi` req, `500m/256Mi` limit; `frontend`: `50m/64Mi` req, `250m/128Mi` limit |
| **Access Control (RBAC)** | No scoped viewer role | `student-viewer` restricted to `get/list/watch` on `pods` (`delete pods` denied) |
| **Network Policy** | Unrestricted Pod-to-Pod ingress | `restrict-backend` (`app: ems-frontend` → `app: ems-backend:5000`) |
| **Pod Security Admission** | Unlabeled namespace | `pod-security.kubernetes.io/warn=restricted` and `enforce=restricted` |

---

## 3. Observed Verification Results (Section 15.8)

- **Workloads (`kubectl get pods -n ems-lab`):** `ems-backend` (`1/1 Running`, `0` restarts) and `ems-frontend` (`1/1 Running`, `0` restarts).
- **Backend Identity & Capabilities:** `uid=1000(node) gid=1000(node)`, `CapEff: 0000000000000000`, `NoNewPrivs: 1`.
- **Read-Only RootFS:**
  - `touch /app/security-test.txt` (`ems-backend`) → failed (`Read-only file system`).
  - `touch /tmp/security-test.txt` (`ems-backend`) → succeeded.
  - `touch /usr/share/nginx/html/security-test.txt` (`ems-frontend`) → failed (`Read-only file system`).
- **RBAC (`kubectl auth can-i`):** `get pods` as `student-viewer` → `yes`; `delete pods` as `student-viewer` → `no`.
- **Connectivity & NetworkPolicy Note:** `ems-frontend` → `http://127.0.0.1:8080/api/health` returned `{"status":"ok","service":"mern-ems","database":"Connected"}`. After applying `restrict-backend`, `busybox:1.36` could still reach `http://backend:5000/api/health`, confirming that Docker Desktop's default single-node CNI does not enforce `NetworkPolicy` dataplane blocking without a NetworkPolicy-capable CNI (e.g., Calico/Cilium).
- **Evidence Saved:** `security-reports/hardening/k8s/before/` and `security-reports/hardening/k8s/after/` (`resources.txt`, `backend-pod.json`, `frontend-pod.json`).
