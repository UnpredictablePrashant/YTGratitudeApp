# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/api-gateway/package*.json ./
RUN npm install

# Production stage
FROM node:24-alpine AS runner
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/api-gateway/ .
COPY protos/ protos/
EXPOSE 5000
CMD ["node", "index.js"]