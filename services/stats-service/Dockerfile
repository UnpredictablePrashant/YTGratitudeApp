# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/stats-service/package*.json ./
RUN npm install

# Production stage
FROM node:24-alpine AS runner
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/stats-service/ .
COPY protos/ protos/
EXPOSE 50053
CMD ["node", "index.js"]
