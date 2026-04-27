# 1. 依赖阶段
FROM node:24-alpine AS deps
RUN apk add --no-cache libc6-compat # 很多 Node.js 原生模块需要这个
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci # 使用 ci 确保版本一致

# 2. 构建阶段
FROM node:24-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run build

# 3. 运行阶段
FROM node:24-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# 拷贝构建产物
COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000
ENV PORT 3000

CMD ["node", "server.js"]
