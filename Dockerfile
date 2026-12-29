# صورة إنتاج للتطبيق (واجهة Vite + خادم Express/tRPC) على استضافة مُدارة.
# الاستخدام المحلي: docker build -t nbe-smartwatch . && docker run -p 3000:3000 --env-file .env nbe-smartwatch
# syntax=docker/dockerfile:1

FROM node:22-slim AS base
ENV PNPM_HOME=/pnpm
ENV PATH=$PNPM_HOME:$PATH
RUN npm install -g pnpm@10.4.1
WORKDIR /app

FROM base AS deps
COPY package.json pnpm-lock.yaml ./
COPY patches ./patches
RUN pnpm install --frozen-lockfile

FROM deps AS build
COPY . .
RUN pnpm build

FROM base AS runtime
ENV NODE_ENV=production
ENV PORT=3000
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/drizzle ./drizzle
COPY --from=build /app/storage-local ./storage-local
COPY package.json pnpm-lock.yaml drizzle.config.ts tsconfig.json ./
EXPOSE 3000
# تُطبَّق ترحيلات قاعدة البيانات عند الإقلاع؛ إن تعذّر الاتصال بالقاعدة يبدأ الخادم مع تحذير.
CMD ["sh", "-c", "pnpm db:migrate || echo '[deploy] database migration skipped'; node dist/index.js"]
