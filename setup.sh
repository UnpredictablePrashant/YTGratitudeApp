#!/bin/bash

# YTGratitudeApp Quick Start Setup Script
# This script automates dependency installation, database creation, and service configuration.

echo "🌟 Starting YTGratitudeApp Setup..."

# 1. Define Directories
SERVICES=(
  "services/api-gateway"
  "services/entries-service"
  "services/moods-service"
  "services/moods-api"
  "services/stats-service"
  "services/stats-api"
  "services/files-service"
  "services/server-main"
)
CLIENT_DIR="client"

# 2. Install Dependencies
echo "📦 Installing npm dependencies (this may take a minute)..."
(cd $CLIENT_DIR && npm install)
for dir in "${SERVICES[@]}"; do
  echo "👉 Installing for $dir..."
  (cd $dir && npm install)
done

# 3. Initialize Protos
echo "📑 Synchronizing gRPC proto files..."
mkdir -p services/entries-service/protos \
         services/moods-service/protos \
         services/stats-service/protos \
         services/api-gateway/protos \
         services/moods-api/protos \
         services/stats-api/protos

cp protos/entries.proto services/entries-service/protos/
cp protos/entries.proto services/api-gateway/protos/
cp protos/moods.proto services/moods-service/protos/
cp protos/moods.proto services/moods-api/protos/
cp protos/stats.proto services/stats-service/protos/
cp protos/stats.proto services/stats-api/protos/

# 4. Database Setup
echo "🗄️  Setting up PostgreSQL..."
if command -v createdb &> /dev/null; then
  # Try to create the database if it doesn't exist
  createdb gratitude 2>/dev/null || echo "Info: Database 'gratitude' already exists or failed to create."
  
  # Ensure the postgres user has a password (defaulting to 'password' for local dev)
  psql -d gratitude -c "ALTER USER $(whoami) WITH PASSWORD 'password';" 2>/dev/null || true
  echo "✅ Database 'gratitude' is ready."
else
  echo "⚠️  Warning: 'createdb' command not found. Please ensure PostgreSQL is installed and running."
fi

# 5. Environment Configuration
echo "⚙️  Configuring environment variables..."
if [ ! -f .env ]; then
  if [ -f .env.template ]; then
    cp .env.template .env
    echo "✅ Created .env from template."
  else
    cat <<EOF > .env
# Postgres Configuration
PGUSER=$(whoami)
PGHOST=localhost
PGDATABASE=gratitude
PGPASSWORD=password
PGPORT=5432

# External Services
OPENAI_API_KEY=your_openai_key_here
S3_BUCKET=your_s3_bucket_name

# gRPC Service Addresses (Local Dev)
ENTRIES_SERVICE_ADDR=localhost:50051
MOODS_SERVICE_ADDR=localhost:50052
STATS_SERVICE_ADDR=localhost:50053
EOF
    echo "✅ Created new .env file."
  fi
else
  echo "ℹ️  .env file already exists, skipping."
fi

# 6. Final Permissions
chmod +x start-all.sh
chmod +x setup.sh

echo ""
echo "✨ SETUP COMPLETE! ✨"
echo "-------------------------------------------------------"
echo "To start the application locally (without Docker):"
echo "  ./start-all.sh"
echo ""
echo "To start the application with Docker (Recommended):"
echo "  ./docker-start.sh"
echo ""
echo "Note: Update your .env file with your OpenAI and AWS keys"
echo "to enable AI Mentor and File Library features."
echo "-------------------------------------------------------"
