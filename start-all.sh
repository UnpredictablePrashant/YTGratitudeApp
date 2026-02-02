#!/bin/bash

# Load environment variables from .env if it exists
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
else
  echo "Error: .env file not found."
  echo "Please copy .env.template to .env and fill in your credentials."
  exit 1
fi

echo "🚀 Starting YTGratitudeApp services..."

# Function to stop all background processes on exit
cleanup() {
  echo "🛑 Terminating all services..."
  kill $(jobs -p)
  exit
}
trap cleanup SIGINT

# gRPC Services (Data Layer)
echo "Starting gRPC services..."
(cd services/entries-service && npm start) &
(cd services/moods-service && npm start) &
(cd services/stats-service && npm start) &

sleep 2 # Give gRPC services a moment to start

# REST Facades
echo "Starting REST facades..."
(cd services/api-gateway && npm start) &
(cd services/moods-api && npm start) &
(cd services/stats-api && npm start) &
(cd services/files-service && npm start) &
(cd services/server-main && npm start) &

sleep 2

# Frontend
echo "Starting React client..."
(cd client && npm start) &

echo "✨ All services are starting up!"
echo "Press Ctrl+C to stop all services."

# Wait for all background processes
wait
