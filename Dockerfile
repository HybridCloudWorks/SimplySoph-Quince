# Node 24 to match package.json engines and CI; the digest makes every build use the same image.
# Dependabot proposes new digests for this tag, never a new major version.
FROM node:24-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*
WORKDIR /app
# npm's "new major version" and "looking for funding" notices are noise in an
# image build: the npm version comes from the pinned Node image above.
ENV NPM_CONFIG_UPDATE_NOTIFIER=false NPM_CONFIG_FUND=false
COPY package.json package-lock.json ./
# The local stand-in for the deprecated node-domexception (package.json
# overrides) must be there before npm ci links it.
COPY vendor ./vendor
RUN npm ci
COPY scripts/build-pages.mjs scripts/images.mjs ./scripts/
COPY site ./site
COPY server ./server
COPY emails ./emails
RUN npm run build && npm prune --omit=dev
USER node
ENV NODE_ENV=production PORT=8080 HOST=0.0.0.0
EXPOSE 8080
CMD ["node", "server/start.mjs"]
