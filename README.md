# AccuKnox DevOps Trainee Practical Assessment

Complete implementation of the Wisecow containerization, Kubernetes deployment with TLS/HTTPS, GitHub Actions CI/CD, and Linux health monitoring scripts.

---

## System & Application Architecture

```mermaid
flowchart TD
    %% CI/CD Pipeline
    Dev([Developer Push]) -->|Git Push| GH[GitHub Repository]
    GH -->|Auto Trigger| GHA[GitHub Actions CI/CD]
    GHA -->|Build & Push Image| DH[(Docker Hub: srimathi31/wisecow)]

    %% User Request & TLS Flow
    Browser([Chrome Browser Request]) -->|HTTPS / TLSv1.3| Ing[NGINX Ingress Controller]
    Secret[(K8s TLS Secret: Certificate + Key)] -.->|Decrypts HTTPS| Ing
    Ing -->|HTTP Port 80| Svc[Kubernetes Service: wisecow-service]
    DH -.->|Pulls Image| Pod
    Svc -->|Forwards to Port 4499| Pod[Wisecow Pods: wisecow.sh + Netcat + Cowsay]
    Pod -->|Returns Cow HTML Response| Browser

    %% Problem Statement 2 Scripts
    S1[Script 1: system_health_monitor.sh] -.->|Monitors CPU, RAM, Disk > 80%| Node[(Linux Server / K8s Node)]
    S2[Script 2: app_health_checker.sh] -.->|Checks HTTP 200 Status: UP / DOWN| Svc
```

---
## How to Run

### 1. Run with Docker
```bash
docker build -t srimathi31/wisecow:latest .
docker run -d -p 4499:4499 --name wisecow srimathi31/wisecow:latest
```
Open in browser: `http://localhost:4499`

### 2. Deploy on Kubernetes
```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods
kubectl get svc
```
Access using NodePort: `http://<Node-IP>:30080`

### 3. Run Monitoring Scripts
```bash
# System Health Monitor
chmod +x scripts/system_health_monitor.sh
./scripts/system_health_monitor.sh

# Application Health Checker
chmod +x scripts/app_health_checker.sh
./scripts/app_health_checker.sh http://localhost:4499
```

## Problem Statement 1: Wisecow Containerisation & Kubernetes Deployment

### 1. Dockerization
**Question / Requirement:**
Develop a Dockerfile to build a container image of the Wisecow application and push it to a container registry.

**What I Implemented:**
- Created an Ubuntu 22.04 `Dockerfile` installing `fortune-mod`, `cowsay`, and `netcat-openbsd`.
- Added `/usr/games` to `PATH` so `wisecow.sh` locates the binaries properly.
- Exposed port `4499` and pushed the image to Docker Hub (`srimathi31/wisecow:latest`).

```bash
docker build -t srimathi31/wisecow:latest .
docker run -d --name wisecow-test -p 4499:4499 srimathi31/wisecow:latest
docker push srimathi31/wisecow:latest
```

**Verification Screenshots:**
![Docker Build and Run](screenshots/01-docker-build-run.png)
![Wisecow Browser Output](screenshots/02-wisecow-browser.png)
![Docker Hub Registry](screenshots/03-dockerhub-push.png)

---

### 2. Kubernetes Deployment & Service
**Question / Requirement:**
Create Kubernetes manifest files to deploy the Wisecow application and expose it as a Kubernetes Service.

**What I Implemented:**
- Created `k8s/deployment.yaml` running 2 replicas of `srimathi31/wisecow:latest` on container port `4499`.
- Created `k8s/service.yaml` exposing the pods via `NodePort` `30080` mapped to target port `4499`.

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods
kubectl get svc
```

**Verification Screenshot:**
![Kubernetes Pods and Service](screenshots/04-k8s-pods-svc.png)

---

### 3. TLS / HTTPS Security [Challenge Goal]
**Question / Requirement:**
Configure secure TLS communication for the Wisecow application on Kubernetes.

**What I Implemented:**
- Generated a self-signed TLS certificate and private key for `wisecow.local` using OpenSSL.
- Stored them in a Kubernetes TLS Secret (`wisecow-tls-secret`) and removed local key files for security.
- Deployed NGINX Ingress Controller and applied `k8s/ingress.yaml` to terminate TLSv1.3 traffic and route requests to `wisecow-service`.

```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout tls.key -out tls.crt -subj "/CN=wisecow.local/O=wisecow"
kubectl create secret tls wisecow-tls-secret --cert=tls.crt --key=tls.key
rm -f tls.key tls.crt
kubectl apply -f k8s/ingress.yaml
curl -vk --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443
```

**Verification Screenshots:**
![HTTPS TLS Handshake](screenshots/05-tls-https-curl.png)
![HTTPS TLS Cow Response](screenshots/05-tls-https-curl2.png)


---

### 4. CI/CD Pipeline with GitHub Actions [Challenge Goal]
**Question / Requirement:**
Automate Docker image build and push on every commit using GitHub Actions, and outline Continuous Deployment.

**What I Implemented:**
- **Continuous Integration (Implemented & Verified):** Created `.github/workflows/ci-cd.yml` triggered automatically on every push to `main`. It authenticates using encrypted GitHub Secrets (`DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`), builds the Docker image, and pushes dual tags (`latest` and `${{ github.sha }}`) to Docker Hub.
- **Continuous Deployment (Architecture Outlined for Cloud Clusters):** Because this assessment cluster runs inside a local `kind` environment without public inbound exposure, the automated `kubectl` deployment step is omitted from `ci-cd.yml`. In a cloud-hosted cluster (such as AWS EKS or GKE), adding a deploy job authenticated via an encrypted `KUBECONFIG` secret running `kubectl set image deployment/wisecow-deployment wisecow-container=$DOCKERHUB_USERNAME/wisecow:${{ github.sha }}` completes zero-downtime rolling updates.

**Verification Screenshot:**
![GitHub Actions Workflow](screenshots/06-github-actions.png)

---

## Problem Statement 2: Linux Monitoring Scripts

### 1. System Health Monitoring Script
**Question / Requirement:**
Monitor Linux CPU, memory, disk usage, and running processes, alerting when usage exceeds 80%.

**What I Implemented:**
- Created `scripts/system_health_monitor.sh` using `top`, `free`, `df`, and `ps` to check resource thresholds (`>80%`), log alerts to `system_health.log`, and list the top 5 CPU-consuming processes.

```bash
chmod +x scripts/system_health_monitor.sh
./scripts/system_health_monitor.sh
```

**Verification Screenshot:**
![System Health Script](screenshots/07-system-health-script.png)

---

### 2. Application Health Checker
**Question / Requirement:**
Assess application uptime using HTTP status codes and accurately report UP or DOWN.

**What I Implemented:**
- Created `scripts/app_health_checker.sh` using `curl` to verify HTTP status codes (`200-399` = `[UP]`, otherwise `[DOWN]`).

```bash
chmod +x scripts/app_health_checker.sh
./scripts/app_health_checker.sh http://localhost:8080
./scripts/app_health_checker.sh http://localhost:9999
```

**Verification Screenshot:**
![Application Health Script](screenshots/08-app-health-script.png)
---

## Challenges Faced & Troubleshooting

1. **Missing `cowsay` & `fortune` in Container `PATH`:**
   - *Issue:* Running the container initially failed with `Install prerequisites.` because Ubuntu installs `cowsay` and `fortune` inside `/usr/games`, which is excluded from the default non-interactive `PATH`.
   - *Fix:* Added `ENV PATH="/usr/games:${PATH}"` in the `Dockerfile` so `wisecow.sh` locates both binaries cleanly.

2. **Browser Rendering Raw `<pre>` Tags:**
   - *Issue:* The upstream `wisecow.sh` sends `HTTP/1.1 200` without a `Content-Type` header, causing modern browsers to render `<pre>` tags as literal plain text.
   - *Fix:* Added `Content-Type: text/html` to the HTTP response headers in `wisecow.sh` so browsers render the ASCII cow properly.

3. **TLS Termination & Self-Signed Certificate Verification:**
   - *Issue:* Exposing the service securely over HTTPS required terminating TLS before traffic reached the plain HTTP container on port `4499`.
   - *Fix:* Generated a 2048-bit RSA certificate for `wisecow.local`, stored it in a Kubernetes TLS `Secret` (`wisecow-tls-secret`), removed local private keys from the repository, and verified `TLSv1.3` handshake using `curl --resolve`.

4. **CI/CD Registry Authentication:**
   - *Issue:* GitHub Actions initially failed Docker Hub authentication (`Username and password required`) prior to secret configuration.
   - *Fix:* Configured encrypted repository secrets (`DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`) under GitHub Actions Secrets to authenticate and push dual-tagged (`latest` and commit SHA) images securely.

