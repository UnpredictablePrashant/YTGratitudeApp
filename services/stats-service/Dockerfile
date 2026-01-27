# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/stats-service/package*.json ./
RUN npm install --only=production

# Production stage
FROM alpine:latest
# Install nodejs-current (Node 24 as of current alpine)
RUN apk add --no-cache nodejs-current
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/stats-service/ .
COPY protos/ protos/
EXPOSE 50053
CMD ["node", "index.js"]
