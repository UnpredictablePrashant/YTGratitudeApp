# YTGratitudeApp Documentation

## Overview
This repo is a small microservice-based Gratitude & Mood journal. A React client calls a set of REST endpoints that fan out to gRPC services for data in Postgres, plus an S3-backed files service and an OpenAI-backed AI mentor flow.

## Architecture
High-level flow (default ports shown):

Client (React, :3000)
  -> /api/journal/*  -> api-gateway (:5000) -> gRPC entries-service (:50051) -> Postgres (entries)
  -> /api/ai/*       -> api-gateway (:5000) -> OpenAI API
  -> /api/moods/*    -> moods-api (:5002)   -> gRPC moods-service (:50052) -> Postgres (moods)
  -> /api/stats/*    -> stats-api (:5003)   -> gRPC stats-service (:50053) -> Postgres (entries, moods)
  -> /api/files/*    -> files-service (:5004) -> S3
  -> /api/server/*   -> server-main (:5001) -> Postgres (values, entries) [legacy]

gRPC contracts live in `protos/*.proto`. Each gRPC service currently loads proto files from a local `protos/` folder inside its service directory, so copy or symlink the files from `/protos` before running (see setup below).

## Services
- `client`: React UI with journal, moods, stats, files, and AI mentor views.
- `services/api-gateway`: REST facade for journal entries + AI endpoints (OpenAI).
- `services/entries-service`: gRPC service for journal entries (Postgres).
- `services/moods-api`: REST facade for moods (gRPC).
- `services/moods-service`: gRPC service for moods (Postgres).
- `services/stats-api`: REST facade for stats (gRPC).
- `services/stats-service`: gRPC service that aggregates entries + moods in Postgres.
- `services/files-service`: REST file upload/list/download backed by S3.
- `services/server-main`: legacy Express server with `/values` and `/entries` endpoints.

## Environment variables
Set these in the shell before starting each service (no dotenv loader is used).

### Postgres (used by entries-service, moods-service, stats-service, server-main)
- `PGUSER`: Postgres user
- `PGHOST`: Postgres host
- `PGDATABASE`: Database name
- `PGPASSWORD`: Postgres password
- `PGPORT`: Postgres port (e.g. 5432)

### gRPC services
- `HOST`: bind host (default `0.0.0.0`) for entries-service, moods-service, stats-service
- `PORT`: gRPC port
  - entries-service default: `50051`
  - moods-service default: `50052`
  - stats-service default: `50053`

### REST services
- api-gateway
  - `PORT` (default `5000`)
  - `ENTRIES_SERVICE_ADDR` (default `entries-cluster-ip-service:50051`)
  - `OPENAI_API_KEY` (required for AI endpoints)
  - `OPENAI_MODEL` (default `gpt-4o-mini`)
- moods-api
  - `PORT` (default `5002`)
  - `MOODS_SERVICE_ADDR` (default `moods-service-cluster-ip-service:50052`)
- stats-api
  - `PORT` (default `5003`)
  - `STATS_SERVICE_ADDR` (default `stats-service-cluster-ip-service:50053`)
- files-service
  - `PORT` (default `5004`)
  - `AWS_REGION` (default `us-east-1`)
  - `S3_BUCKET` (required)
  - `S3_PREFIX` (optional key prefix)
  - `FILE_MAX_MB` (default `10`)
  - AWS credentials are picked up from the default AWS SDK chain (for example `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, optional `AWS_SESSION_TOKEN`).
- server-main
  - `PORT` (default `5001`)
  - Postgres vars listed above

## Database setup
The services create tables automatically on startup, but the database and user must exist.

Required Postgres tables:
- `entries` (created by entries-service, stats-service, server-main)
  - `id SERIAL PRIMARY KEY`
  - `text TEXT NOT NULL`
  - `created_at TIMESTAMPTZ DEFAULT NOW()`
- `moods` (created by moods-service, stats-service)
  - `id SERIAL PRIMARY KEY`
  - `mood TEXT NOT NULL`
  - `note TEXT`
  - `created_at TIMESTAMPTZ DEFAULT NOW()`
- `values` (legacy, created by server-main)
  - `number INT`

Example Postgres bootstrap (adjust to your environment):
```bash
createdb gratitude
createuser gratitude_user
psql -c "ALTER USER gratitude_user WITH PASSWORD 'secret';"
psql -c "GRANT ALL PRIVILEGES ON DATABASE gratitude TO gratitude_user;"
```

## Local development commands
Install dependencies once per package:
```bash
# from repo root
(cd client && npm install)
(cd services/api-gateway && npm install)
(cd services/entries-service && npm install)
(cd services/moods-service && npm install)
(cd services/moods-api && npm install)
(cd services/stats-service && npm install)
(cd services/stats-api && npm install)
(cd services/files-service && npm install)
(cd services/server-main && npm install)
```

Copy proto files into each gRPC service and the gateway:
```bash
mkdir -p services/entries-service/protos services/moods-service/protos services/stats-service/protos services/api-gateway/protos
cp protos/*.proto services/entries-service/protos
cp protos/*.proto services/moods-service/protos
cp protos/*.proto services/stats-service/protos
cp protos/*.proto services/api-gateway/protos
```

Start the backend services (separate terminals):
```bash
# gRPC data services
(cd services/entries-service && npm start)
(cd services/moods-service && npm start)
(cd services/stats-service && npm start)

# REST facades + files
(cd services/api-gateway && npm start)
(cd services/moods-api && npm start)
(cd services/stats-api && npm start)
(cd services/files-service && npm start)
(cd services/server-main && npm start)
```

Run the client:
```bash
(cd client && npm start)
```

### API routing for the client
The frontend calls `/api/...` paths. In development you need a reverse proxy that maps:
- `/api/journal/*` -> `http://localhost:5000/*`
- `/api/ai/*` -> `http://localhost:5000/*`
- `/api/moods/*` -> `http://localhost:5002/*`
- `/api/stats/*` -> `http://localhost:5003/*`
- `/api/files/*` -> `http://localhost:5004/*`
- `/api/server/*` -> `http://localhost:5001/*`

You can use a local reverse proxy (nginx, Caddy, or a small Express proxy) to do this. Without a proxy, update the client to call full URLs.

## 🐳 Containerization & Optimization

The application is fully containerized and optimized for efficiency.

### Quick Start with Docker
The easiest way to run the entire stack is using the provided startup script:
```bash
./docker-start.sh
```
This script handles building optimized images, setting up the network, and launching all 10 services (including Postgres).

**Optimizations:**
- **Image Size:** Backend service images have been reduced by ~45% using multi-stage builds and Alpine Linux.
- **Nginx Proxy:** A consolidated Nginx configuration handles SPA routing and API proxying on port `80`.
- **Automatic Setup:** `docker-start.sh` and `push-to-dockerhub.sh` automate common tasks.

### Pushing to Docker Hub
To tag and push images to your own Docker Hub repository:
```bash
./push-to-dockerhub.sh <your_username>
```

## ☸️ Kubernetes Deployment

The repo includes full Kubernetes manifests for production-like deployments.

### Local Kubernetes Setup
If you have `kubectl` and a cluster (like Minikube or Docker Desktop K8s) running:

1. **Configure Secrets:**
   Update `k8s/config.yaml` with your base64 encoded secrets or use:
   ```bash
   kubectl create secret generic ytgratitude-secrets \
     --from-literal=POSTGRES_PASSWORD=password \
     --from-literal=OPENAI_API_KEY=your_key \
     --from-literal=S3_BUCKET=your_bucket
   ```

2. **Deploy Everything:**
   ```bash
   ./k8s/k8s-deploy.sh
   ```

### Manifests Overview
- `k8s/config.yaml`: Centralized ConfigMap and Secret for all services.
- `k8s/postgres.yaml`: PersistentVolumeClaim and Deployment for the database.
- `k8s/backend-services.yaml`: gRPC services (Entries, Moods, Stats).
- `k8s/api-services.yaml`: REST APIs and Gateway.
- `k8s/client.yaml`: Frontend with LoadBalancer access.

