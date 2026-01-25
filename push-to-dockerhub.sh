#!/bin/bash

# YTGratitudeApp Docker Hub Push Script

if [ -z "$1" ]; then
  echo "❌ Error: Please provide your Docker Hub username."
  echo "Usage: ./push-to-dockerhub.sh <your_dockerhub_username>"
  exit 1
fi

DOCKER_USER=$1
TAG=${2:-latest}

echo "🚢 Preparing to push YTGratitudeApp images to Docker Hub for user: $DOCKER_USER"

# List of services to push
SERVICES=(
  "api-gateway"
  "entries-service"
  "moods-service"
  "stats-service"
  "moods-api"
  "stats-api"
  "files-service"
  "server-main"
  "client"
)

# 1. Build the images first using docker-compose
echo "🔨 Building images..."
docker-compose build

# 2. Tag and Push each service
for SERVICE in "${SERVICES[@]}"; do
  IMAGE_NAME="ytgratitudeapp-$SERVICE"
  LOCAL_IMAGE="$IMAGE_NAME"
  REMOTE_IMAGE="$DOCKER_USER/$IMAGE_NAME:$TAG"

  echo "🏷️  Tagging $LOCAL_IMAGE as $REMOTE_IMAGE..."
  docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE"

  echo "⬆️  Pushing $REMOTE_IMAGE..."
  docker push "$REMOTE_IMAGE"
done

echo ""
echo "✅ All images have been pushed successfully!"
echo "-------------------------------------------------------"
echo "Your images are now available at:"
for SERVICE in "${SERVICES[@]}"; do
  echo "👉 https://hub.docker.com/r/$DOCKER_USER/ytgratitudeapp-$SERVICE"
done
echo "-------------------------------------------------------"
