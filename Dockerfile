# syntax=docker/dockerfile:1
FROM node:lts-alpine3.25@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS builder
WORKDIR /app

ARG TAG=1.0.0

COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci

COPY . .
RUN npm run build -- --env shortVersion --env ver=$TAG
RUN mkdir -p /app/plugin-only \
    && find /app/dist/v$TAG -maxdepth 1 -type f -exec cp {} /app/plugin-only/ \;

FROM nginx:1.30-alpine-slim@sha256:2192246648c6f5e77d39051cc572201eca0eb006a4bad0347eeab4768415b682 AS runner
ARG TAG=1.0.0

COPY --from=builder --chown=1001:0 --chmod=0775 /app/nginxconf/*.sh /docker-entrypoint.d/.
COPY --from=builder --chown=1001:0 --chmod=0664 /app/nginxconf/jitsi.conf.template /etc/nginx/templates/jitsi.conf.template
COPY --from=builder --chown=1001:0 --chmod=0664 /app/nginxconf/ssl.inc.template /app/nginxconf/http.inc.template /tmp
COPY --from=builder --chown=1001:0 --chmod=0664 /app/dist/v$TAG/manifests/ /usr/share/nginx/html/manifests/v$TAG/
COPY --from=builder --chown=1001:0 --chmod=0664 /app/plugin-only/ /usr/share/nginx/html/plugin/v$TAG/
COPY --from=builder --chown=1001:0 --chmod=0664 /app/dist/v$TAG/configs/ /usr/share/nginx/html/configs/v$TAG/
COPY --from=builder --chown=1001:0 --chmod=0664 /app/dist/v$TAG/assets/ /usr/share/nginx/html/plugin/v$TAG/assets/

RUN mkdir -p /data /var/run/ssl \
    && rm -rf /etc/nginx/conf.d/default.conf /etc/nginx/nginx.conf \
    && touch /var/run/nginx.pid \
    && chgrp -R 0 \
        /usr/share/nginx/html \
        /etc/nginx/conf.d \
        /etc/nginx/templates \
        /var/log/nginx \
        /var/cache/nginx \
        /var/run/ssl \
        /var/run/nginx.pid \
        /etc/nginx/templates \
        /data \
    && chmod -R g+rwX \
        /usr/share/nginx/html \
        /etc/nginx/conf.d \
        /etc/nginx/templates \
        /var/log/nginx \
        /var/cache/nginx \
        /var/run/ssl \
        /var/run/nginx.pid \
        /etc/nginx/templates \
        /data


COPY --from=builder --chown=1001:0 --chmod=0664 /app/nginxconf/nginx.conf /etc/nginx/nginx.conf

USER 1001:0

EXPOSE 8080

CMD ["nginx","-g","daemon off;"]
