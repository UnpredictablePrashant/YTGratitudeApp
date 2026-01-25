# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
COPY services/moods-api/package*.json ./
RUN npm install

# Production stage
FROM node:24-alpine AS runner
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY services/moods-api/ .
COPY protos/ protos/
EXPOSE 5002
CMD ["node", "index.js"]
