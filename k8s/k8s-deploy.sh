#!/bin/bash

# YTGratitudeApp Kubernetes Deployment Script

echo "🚀 Starting Kubernetes deployment for YTGratitudeApp..."

# 1. Create directory for K8s if not exists (though it should)
mkdir -p k8s

# 2. Apply ConfigMap and Secret
echo "📄 Applying ConfigMap and Secrets..."
kubectl apply -f k8s/config.yaml

# 3. Apply Postgres (Database)
echo "💾 Deploying PostgreSQL..."
kubectl apply -f k8s/postgres.yaml

# Wait for Postgres to be ready (optional but good)
echo "⏳ Waiting for Postgres to be ready..."
kubectl wait --for=condition=available --timeout=60s deployment/db

# 4. Apply Backend Services (gRPC)
echo "⚙️  Deploying Backend Services..."
kubectl apply -f k8s/backend-services.yaml

# 5. Apply API Services
echo "☁️  Deploying API Services..."
kubectl apply -f k8s/api-services.yaml

# 6. Apply Client (Frontend)
echo "🌐 Deploying Client..."
kubectl apply -f k8s/client.yaml

echo "✅ Deployment complete!"
echo "-------------------------------------------------------"
echo "Check status with: kubectl get pods"
echo "Check services with: kubectl get svc"
echo "-------------------------------------------------------"
