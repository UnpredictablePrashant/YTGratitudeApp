#!/bin/bash

# YTGratitudeApp Kubernetes Deployment Script (Organized)

echo "🚀 Starting Kubernetes deployment for YTGratitudeApp..."

# 1. Apply Base Configs (ConfigMap, Secrets, PVC)
echo "📄 Applying Base Configurations..."
kubectl apply -f k8s/base/

# 2. Apply Services (to establish internal DNS)
echo "⚙️  Applying Services..."
kubectl apply -f k8s/services/

# 3. Apply Deployments
echo "☁️  Applying Deployments..."
kubectl apply -f k8s/deployments/

echo "✅ All manifests applied!"
echo "-------------------------------------------------------"
echo "Check status with: kubectl get pods"
echo "Check services with: kubectl get svc"
echo "-------------------------------------------------------"
