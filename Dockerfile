FROM node:24-bookworm-slim AS backend-deps

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

FROM node:24-bookworm-slim AS frontend-build

WORKDIR /app/angular-app
COPY angular-app/package.json angular-app/package-lock.json ./
RUN npm ci
COPY angular-app/ ./
RUN npm run build

FROM node:24-bookworm-slim AS production

WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3000
ENV DB_PATH=/data/agenda-clara.db

COPY --from=backend-deps /app/node_modules ./node_modules
COPY package.json ./
COPY server/ ./server/

COPY --from=frontend-build \
    /app/angular-app/dist/angular-app/browser \
    ./angular-app/dist/angular-app/browser

RUN mkdir -p /data
EXPOSE 3000

CMD ["node", "server/app.js"]
