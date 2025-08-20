# Ref: https://zenn.dev/jrsyo/articles/e42de409e62f5d#%E9%81%B8%E6%8A%9E%E8%82%A2-3.-ubuntu-%2B-slim-%E3%82%A4%E3%83%A1%E3%83%BC%E3%82%B8-(%E3%83%90%E3%83%A9%E3%83%B3%E3%82%B9-%E2%97%8E)
# base
FROM node:24-slim AS node
FROM ubuntu:focal-20250404 AS base
# デフォルトはproduction
ENV NODE_ENV=production

EXPOSE 5173

# nodeのバイナリのみをコピー
COPY --from=node /usr/local/include/ /usr/local/include/
COPY --from=node /usr/local/lib/ /usr/local/lib/
COPY --from=node /usr/local/bin/ /usr/local/bin/

# create node user and group, then create app dir
RUN groupadd --gid 1000 node \
    && useradd --uid 1000 --gid node --shell /bin/bash --create-home node \
    && mkdir /app \
    && chown -R node:node /app

WORKDIR /app
USER node
COPY --chown=node:node app/package*.json app/yarn*.lock ./
RUN npm ci && npm cache clean --force

#### dev ####
# no source to be added, and assumes bind mount
FROM base AS dev
ENV NODE_ENV=development
ENV PATH=/app/node_modules/.bin:$PATH
CMD ["npm", "run", "dev"]

#### source ####
FROM base AS source
COPY --chown=node:node . .

#### prod ####
FROM source AS prod
CMD ["npm", "run", "build"]
