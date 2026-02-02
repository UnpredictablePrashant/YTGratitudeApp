#!/bin/bash

# YTGratitudeApp Docker Startup Script
# This script manages the lifecycle of the containerized application.

echo "🐳 Starting YTGratitudeApp in Docker..."

# 1. Check if Docker is running
if ! docker info > /dev/null 2>&1; then
  echo "❌ Error: Docker is not running. Please start Docker Desktop/Daemon first."
  exit 1
fi

# 2. Check for .env file
if [ ! -f .env ]; then
  echo "⚠️  Warning: .env file not found. AI and File features may not work."
  echo "   Run ./setup.sh first to generate a template."
fi

# 3. Clean up existing containers (optional but recommended for a clean start)
if [[ "$1" == "--clean" ]]; then
  echo "🧹 Cleaning up existing containers and volumes..."
  docker-compose down -v
fi

# 4. Build and Start Services
echo "🚀 Building and launching services (this may take a moment)..."
docker-compose up --build -d

# 5. Wait for basic health check
echo "⏳ Waiting for services to initialize..."
sleep 5

# 6. Display Service Status
echo "-------------------------------------------------------"
docker-compose ps
echo "-------------------------------------------------------"

echo ""
echo "✨ APPLICATION READY! ✨"
echo "-------------------------------------------------------"
echo "👉 Web App:      http://localhost"
echo "👉 API Gateway:  http://localhost:5000"
echo "👉 Postgres:     localhost:5432 (User: postgres)"
echo "-------------------------------------------------------"
echo ""
echo "📜 To view logs, run:       docker-compose logs -f"
echo "🛑 To stop the app, run:    docker-compose down"
echo "-------------------------------------------------------"
