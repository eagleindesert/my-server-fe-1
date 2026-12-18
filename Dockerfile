# Stage 1: Build the static SvelteKit application
FROM node:25-alpine AS builder

WORKDIR /app

# Copy package.json and package-lock.json first to leverage Docker cache
COPY package.json package-lock.json ./

# Install dependencies cleanly
RUN npm ci

# Copy the rest of the application code
COPY . .

# Build static assets into /app/build
RUN npm run build

# Stage 2: Serve static files with unprivileged Nginx
FROM nginx/nginx-unprivileged:stable-alpine AS runner

# Apply Alpine security patches and remove default Nginx web root files
USER root
RUN apk upgrade --no-cache && rm -rf /usr/share/nginx/html/*
USER 101

# Copy custom Nginx config (listening on port 4173)
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf

# Copy only the generated static build output
COPY --from=builder --chown=101:101 /app/build /usr/share/nginx/html

# Keep port 4173 for compatibility with existing Kubernetes Service/Deployment
EXPOSE 4173

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["wget", "-q", "--spider", "http://127.0.0.1:4173/"]

CMD ["nginx", "-g", "daemon off;"]
