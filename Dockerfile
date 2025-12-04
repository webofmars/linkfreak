FROM node:22 AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable
COPY ./ /app/
WORKDIR /app

#hadolint-ignore:SecretsUsedInArgOrEnv
ENV DATABASE_URL="postgresql://linkfree:changeme@postgresql:5432/linkfree?sslmode=require" \
    ANALYTICS_PASSWORD="demo" \
    NEXT_PUBLIC_SITE_URL="http://127.0.0.1:3000"

FROM base AS prod-deps
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --prod --frozen-lockfile

FROM base AS dev
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile
ENTRYPOINT ["pnpm", "dev"]

FROM base AS build
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile
RUN pnpm run build

FROM base AS prod
COPY --from=prod-deps /app/node_modules /app/node_modules
COPY --from=build /app/.next /app/.next
COPY --from=build /app/next-env.d.ts /app/next-env.d.ts

USER 1000
ENTRYPOINT [ "pnpm", "run", "start" ]
