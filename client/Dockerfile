# Build stage
FROM node:24-alpine AS builder
WORKDIR /app
# Build from root context
COPY client/package*.json ./
RUN npm install
COPY client/ .
# Inject environment variables for the build if needed (React handles REACT_APP_ prefix)
RUN npm run build

# Production stage using Nginx
FROM nginx:stable-alpine AS runner
# Copy build artifacts to nginx public folder
COPY --from=builder /app/build /usr/share/nginx/html
# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
