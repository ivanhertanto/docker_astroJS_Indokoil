# syntax=docker/dockerfile:1

# ==========================================
# Base Stage (Debian-based)
# ==========================================
FROM node:24-slim AS base
WORKDIR /app
# Copy dependency manifests
COPY package*.json ./
# Install all dependencies
RUN npm install

# ==========================================
# Development Stage
# Uses Debian (node:20-slim) as requested
# ==========================================
FROM base AS development
# Set environment variable
ENV NODE_ENV=development
# Copy source files
COPY . .
# Astro's default dev port
EXPOSE 4321
# Run Astro dev server, binding to all interfaces for Docker access
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0"]

# ==========================================
# Build Stage
# ==========================================
FROM base AS build
COPY . .
# Build the Astro project for production
RUN npm run build

# ==========================================
# Production Stage
# Uses an extremely minimal Alpine Linux image
# ==========================================
FROM nginx:alpine AS production
# Copy generated static site from the Debian build stage to the minimal Nginx Alpine image
COPY --from=build /app/dist /usr/share/nginx/html
# Expose standard web port
EXPOSE 80
# Start nginx
CMD ["nginx", "-g", "daemon off;"]

# ------------------------------------------------------------------
# Note: If you ever add an SSR (Server-Side Rendering) adapter to Astro,
# you cannot use Nginx directly. You would replace the Production Stage 
# above with this Node-based Alpine setup instead:
#
# FROM node:20-alpine AS production
# WORKDIR /app
# COPY --from=build /app/dist ./dist
# COPY --from=build /app/node_modules ./node_modules
# COPY --from=build /app/package.json ./
# ENV NODE_ENV=production
# EXPOSE 4321
# CMD ["node", "./dist/server/entry.mjs"]
# ------------------------------------------------------------------