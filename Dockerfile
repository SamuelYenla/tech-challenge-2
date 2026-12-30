# Stage 1: Install production dependencies
FROM node:24-alpine AS builder

WORKDIR /app

COPY app/package.json app/package-lock.json ./

RUN npm ci --omit=dev


# Stage 2: Application runtime
FROM node:24-alpine AS runtime

WORKDIR /app

# Apply operating system security updates
RUN apk upgrade --no-cache

ENV NODE_ENV=production
ENV PORT=3000

# Remove unnecessary package management tools
RUN rm -rf /usr/local/lib/node_modules/npm \
    /usr/local/bin/npm \
    /usr/local/bin/npx \
    /opt/yarn-v* \
    /usr/local/bin/yarn \
    /usr/local/bin/yarnpkg

# Copy production dependencies
COPY --from=builder --chown=node:node \
    /app/node_modules ./node_modules

# Copy application files
COPY --chown=node:node app/package.json app/server.js ./

# Run as a non-root user
USER node

EXPOSE 3000

CMD ["node", "server.js"]
