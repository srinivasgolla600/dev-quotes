# ── Stage 1: Build dependencies ──────────────────────────────────────────────
FROM node:20-alpine AS deps

WORKDIR /app

# Copy only package files first (layer caching — npm install only re-runs if these change)
COPY package.json ./

RUN npm install --omit=dev

# ── Stage 2: Final runtime image ──────────────────────────────────────────────
FROM node:20-alpine

WORKDIR /app

# Copy files with correct ownership so 'node' user can read them
COPY --from=deps --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node server.js ./
COPY --chown=node:node public ./public

# Don't run as root inside the container (security best practice)
USER node

EXPOSE 3000

CMD ["node", "server.js"]
