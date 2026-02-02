# AGENTS.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

YTGratitudeApp is a microservice-based Gratitude & Mood journal with a React client calling REST endpoints that fan out to gRPC services backed by Postgres, S3, and OpenAI.

## Architecture

### Service Communication Pattern
```
React Client (:3000)
  ├─ /api/journal/* → api-gateway (:5000) → entries-service (:50051) → Postgres
  ├─ /api/ai/*     → api-gateway (:5000) → OpenAI API
  ├─ /api/moods/*  → moods-api (:5002)   → moods-service (:50052) → Postgres
  ├─ /api/stats/*  → stats-api (:5003)   → stats-service (:50053) → Postgres
  ├─ /api/files/*  → files-service (:5004) → S3
  └─ /api/server/* → server-main (:5001) → Postgres (legacy)
```

### Service Layers
- **REST Facades**: api-gateway, moods-api, stats-api (Express servers exposing HTTP endpoints)
- **gRPC Services**: entries-service, moods-service, stats-service (gRPC servers with proto contracts)
- **Standalone Services**: files-service (S3 uploads), server-main (legacy endpoints)
- **Client**: React app using http-proxy-middleware for development API routing

### Proto Contracts
- gRPC services use proto definitions from `protos/` directory
- Each gRPC service expects protos copied into its own `protos/` subdirectory
- Proto files: `entries.proto`, `moods.proto`, `stats.proto`
- Services auto-create database tables on startup

## Development Commands

### Initial Setup
```bash
./setup.sh  # Installs dependencies, copies protos, creates DB
```

### Running Services Individually
```bash
# gRPC data services
(cd services/entries-service && npm start)  # Port 50051
(cd services/moods-service && npm start)    # Port 50052
(cd services/stats-service && npm start)    # Port 50053

# REST facades
(cd services/api-gateway && npm start)      # Port 5000
(cd services/moods-api && npm start)        # Port 5002
(cd services/stats-api && npm start)        # Port 5003
(cd services/files-service && npm start)    # Port 5004
(cd services/server-main && npm start)      # Port 5001

# Client
(cd client && npm start)                    # Port 3000
```

### Docker Compose
```bash
docker-compose up --build  # Run entire stack with Postgres
```

### Client Testing
```bash
(cd client && npm test)        # Run tests
(cd client && npm run build)   # Production build
```

### Installing Dependencies
After adding a new npm package to a service:
```bash
(cd services/<service-name> && npm install)
```

### Proto File Management
When modifying proto files in `protos/`, copy them to affected services:
```bash
# For entries.proto changes:
cp protos/entries.proto services/entries-service/protos/
cp protos/entries.proto services/api-gateway/protos/

# For moods.proto changes:
cp protos/moods.proto services/moods-service/protos/
cp protos/moods.proto services/moods-api/protos/

# For stats.proto changes:
cp protos/stats.proto services/stats-service/protos/
cp protos/stats.proto services/stats-api/protos/
```

## Key Patterns

### Environment Variables
Services do NOT use dotenv loaders - all env vars must be exported in the shell before running. See `.env.template` for reference configuration.

**Postgres** (entries-service, moods-service, stats-service, server-main):
- `PGUSER`, `PGHOST`, `PGDATABASE`, `PGPASSWORD`, `PGPORT`

**gRPC Services**:
- `HOST` (default: 0.0.0.0), `PORT` (service-specific)

**REST Services**:
- Each has a `PORT` and service address env vars (e.g., `ENTRIES_SERVICE_ADDR`)
- api-gateway requires `OPENAI_API_KEY` for AI endpoints
- files-service requires `S3_BUCKET` and AWS credentials

### Database Schema
Services create their own tables on startup. Key tables:
- `entries` (id, text, created_at) - shared by entries-service, stats-service, server-main
- `moods` (id, mood, note, created_at) - shared by moods-service, stats-service
- `values` (number) - legacy table in server-main

### Client API Routing
In development, the React client uses `setupProxy.js` to route `/api/*` paths to backend services. In production/Docker, nginx handles this routing.

### Error Handling in gRPC Services
gRPC services use `grpc.status` codes (INVALID_ARGUMENT, INTERNAL) for errors. REST facades translate these to HTTP status codes.

## Common Development Workflows

### Adding a New gRPC Service
1. Define proto contract in `protos/<name>.proto`
2. Create service directory in `services/<name>-service/`
3. Copy proto: `cp protos/<name>.proto services/<name>-service/protos/`
4. Implement gRPC server using `@grpc/grpc-js` and `@grpc/proto-loader`
5. Create REST facade service in `services/<name>-api/` if needed
6. Update `docker-compose.yml` with new service definitions
7. Update client `setupProxy.js` for development routing

### Modifying Database Schema
Services auto-create tables using `CREATE TABLE IF NOT EXISTS` on startup. To modify:
1. Update the table creation SQL in the service's `ensureTables()` function
2. For existing deployments, write migration scripts or manually alter tables
3. Update proto definitions if changing gRPC message structures

### Testing OpenAI Integration
The api-gateway requires `OPENAI_API_KEY` in environment. Test endpoints:
- `GET /ai/healthz` - verify OpenAI configuration
- `POST /ai/insights` - analyze journal entries with AI
- `POST /ai/prompt` - generate journaling prompts

### Debugging Service Communication
1. Check service health: `curl http://localhost:<port>/healthz`
2. Verify gRPC service is running: `lsof -i :<grpc-port>`
3. Check REST facade environment variables match gRPC service addresses
4. In Docker, use service names (e.g., `entries-service:50051`) not `localhost`

## Testing Requirements

When implementing unit tests, ensure:
- All unit test cases have coverage tracking enabled
- Coverage must reach 100% for tests to pass
- Use Jest for client-side testing (`react-scripts test`)
- Backend services currently lack test scripts - add Jest configuration when implementing tests
