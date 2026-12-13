# Playwright image already has Chromium + all its system libraries.
# Keep this tag in sync with the playwright version in package.json.
FROM mcr.microsoft.com/playwright:v1.65.1-noble

# dumb-init runs as PID 1 so the Chromium processes left behind by browser
# restarts are reaped instead of piling up as zombies, and it forwards
# SIGTERM from Railway to node.
RUN apt-get update \
 && apt-get install -y --no-install-recommends dumb-init \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev
COPY . .

ENV NODE_ENV=production
ENTRYPOINT ["/usr/bin/dumb-init", "--"]
CMD ["node", "runner.js"]
