# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/server-main/package*.json ./
RUN npm install --only=production

# Production stage
FROM alpine:latest
RUN apk add --no-cache nodejs-current
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/server-main/ .
EXPOSE 5001
CMD ["node", "index.js"]
