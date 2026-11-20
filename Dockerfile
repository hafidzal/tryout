FROM node:24-bookworm-slim AS dependencies
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

FROM dependencies AS build
COPY index.html vite.config.ts tsconfig.json tailwind.config.ts postcss.config.mjs ./
COPY src ./src
COPY public ./public
ARG PUBLIC_SUPABASE_URL
ARG PUBLIC_SUPABASE_ANON
ARG PUBLIC_SCALEV_CHECKOUT_URL
RUN test -n "$PUBLIC_SUPABASE_URL" && test -n "$PUBLIC_SUPABASE_ANON" \
    && VITE_SUPABASE_URL="$PUBLIC_SUPABASE_URL" \
       VITE_SUPABASE_PUBLISHABLE_KEY="$PUBLIC_SUPABASE_ANON" \
       VITE_SCALEV_CHECKOUT_URL="$PUBLIC_SCALEV_CHECKOUT_URL" \
       VITE_DEV_BYPASS_AUTH=false npm run build

FROM node:24-bookworm-slim AS production
ENV NODE_ENV=production PORT=3001
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
COPY server ./server
USER node
EXPOSE 3001
HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:3001/api/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]
CMD ["node", "server/index.mjs"]
