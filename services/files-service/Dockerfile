# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/files-service/package*.json ./
RUN npm install

# Production stage
FROM node:24-alpine AS runner
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/files-service/ .
EXPOSE 5004
CMD ["node", "index.js"]
