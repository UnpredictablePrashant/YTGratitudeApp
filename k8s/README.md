# ☸️ YTGratitudeApp Kubernetes Deployment

This directory contains the production-grade Kubernetes manifests for the YTGratitudeApp microservices architecture. The manifests are organized into logical subdirectories for better maintainability and concern separation.

## 📁 Directory Structure

- **`base/`**: Core infrastructure components.
  - `configmap.yaml`: Centralized non-sensitive environment variables.
  - `secret.yaml`: Placeholders for sensitive data (Postgres password, AI keys).
  - `postgres-pvc.yaml`: Persistent Volume Claim for database storage.
- **`services/`**: Networking definitions.
  - Individual `-service.yaml` files for each microservice, defining internal DNS and load balancing.
- **`deployments/`**: Workload specifications.
  - Individual `-deployment.yaml` files defining container images, resource limits, and environment mappings.

## � Understanding Kubernetes (The Simple Way)

If you're new to Kubernetes, think of it as a master conductor for a complex orchestra of software. To make everything work, we use two main types of instructions:

### 🚀 What is a Deployment? (The "Worker")
A **Deployment** is like a set of instructions for a manager. It says: *"I want 3 copies of this specific app running at all times. If one crashes, please start a new one automatically."*
- **Why we need it**: It ensures your app stays alive. If a server fails, Kubernetes moves your "Workers" to a healthy server without you doing anything.
- **In this project**: Every microservice (like the `api-gateway` or `moods-service`) has its own Deployment instruction.

### 🔌 What is a Service? (The "Receptionist")
A **Service** is like a receptionist with a permanent desk. While the "Workers" (Deployments) might move around or change their "phone numbers" (IP addresses), the Service stays the same.
- **Why we need it**: It gives other apps a single, stable name to call. Instead of trying to find a specific worker, they just call the "Receptionist" (the Service), who then connects them to a healthy worker.
- **In this project**: We use Services so the `client` can talk to the `api-gateway` consistently, even if the gateway is restarted.

### 📦 Why separate them?
We separate **Deployments** (how to run the app) from **Services** (how to talk to the app) so we can change how the app works (e.g., upgrade to a new version) without changing how others connect to it. It’s like upgrading the kitchen equipment in a restaurant without changing the waiter’s uniform or the menu.

## �🛠️ Prerequisites

1. **Kubernetes Cluster**: Ensure you have a cluster running (e.g., Minikube, Docker Desktop K8s, Kind, or a cloud provider like GKE/EKS).
2. **Kubectl**: Installed and configured to point to your cluster.
   - *Note: If you see "connection refused" errors, your cluster is likely not started.*
3. **Docker Images**: Ensure the images (currently pointing to `bmwmotorrad/*`) are accessible or update them to your own repository.

## ⚙️ Configuration

Before deploying, you must configure your secrets:

1. Open `k8s/base/secret.yaml`.
2. Update the `POSTGRES_PASSWORD`, `OPENAI_API_KEY`, and `S3_BUCKET` fields.
   - Values must be **Base64 encoded**. You can encode a string on macOS/Linux using:
     ```bash
     echo -n "your-secret-value" | base64
     ```
3. Update `k8s/base/configmap.yaml` if you need to change service addresses or AWS regions.

## 🚀 Deployment

Use the provided automation script to apply all manifests in the correct dependency order:

```bash
./k8s/k8s-deploy.sh
```

The script execution order is:
1. **Base** (Storage, Configs, Secrets)
2. **Services** (Networking layer)
3. **Deployments** (Pods and ReplicaSets)

## 🔍 Verification

Check the status of your rollout:

```bash
# View all pods
kubectl get pods

# View all services and their assigned IPs/Ports
kubectl get svc

# Stream logs for a specific service
kubectl logs -f deployment/api-gateway
```

## 🌐 Accessing the App

- **Frontend**: The `client-service` is configured as a `LoadBalancer`. On local clusters (like Minikube), you may need to run `minikube service client` to get an accessible URL.
- **API Access**: The `api-gateway` and other REST APIs are exposed internally but can be accessed via `kubectl port-forward` for debugging:
  ```bash
  kubectl port-forward svc/api-gateway 5000:5000
  ```

---
**Troubleshooting**: If pods are stuck in `ImagePullBackOff`, verify that the image names in the deployment files match your repository and that the images have been pushed to a registry.
