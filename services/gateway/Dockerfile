FROM node:24-alpine AS deps
WORKDIR /app
COPY services/gateway/package.json services/gateway/package-lock.json ./
RUN npm ci --omit=dev

FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production
RUN apk upgrade --no-cache && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
ENV FRONTEND_DIR=/app/frontend
COPY --from=deps /app/node_modules ./node_modules
COPY services/gateway/package.json ./
COPY services/gateway/src ./src
COPY frontend ./frontend
USER node
EXPOSE 8080
CMD ["node", "src/index.js"]