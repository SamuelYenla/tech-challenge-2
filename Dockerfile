
# Base image
FROM node:24-bookworm-slim

# Working directory inside the image
WORKDIR /app

# Application environment
ENV NODE_ENV=production
ENV PORT=3000

# Copy dependency configuration
COPY app/package.json app/package-lock.json ./

# Install production dependencies
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source code
COPY app/server.js ./

# Run as a non-root user
USER node

# Application port
EXPOSE 3000

# Start application
CMD ["node", "server.js"]

