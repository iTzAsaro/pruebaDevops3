# Etapa 1: dependencias de producción, instaladas de forma determinista.
FROM node:24-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts

# Etapa 2: pruebas unitarias DENTRO del contenedor.
# Se usa con: docker build --target test. No forma parte de la imagen final.
FROM node:24-alpine AS test
WORKDIR /app
RUN chown node:node /app
USER node
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --ignore-scripts
COPY --chown=node:node public ./public
COPY --chown=node:node src ./src
COPY --chown=node:node server.js ./server.js
COPY --chown=node:node observability ./observability
COPY --chown=node:node tests ./tests
CMD ["npm", "run", "test:coverage"]

# Etapa 3: imagen final, sin pruebas, sin npm y con usuario no root.
FROM node:24-alpine AS production
WORKDIR /app
ENV NODE_ENV=production
# npm no se usa en ejecución y sus paquetes internos traen CVE.
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
COPY --from=builder --chown=node:node /app/package.json ./package.json
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node public ./public
COPY --chown=node:node src ./src
COPY --chown=node:node server.js ./server.js
COPY --chown=node:node observability ./observability
USER node
EXPOSE 5000
CMD ["node", "server.js"]
