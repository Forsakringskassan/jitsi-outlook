# 1.30-alpine-slim
FROM nginx@sha256:2192246648c6f5e77d39051cc572201eca0eb006a4bad0347eeab4768415b682

ARG TAG=v1.0.0

COPY nginxconf/jitsi.conf.template /etc/nginx/templates/jitsi.conf.template
COPY nginxconf/ssl.inc.template /tmp
COPY nginxconf/http.inc.template /tmp
COPY dist/$TAG /usr/share/nginx/html/temp
COPY nginxconf/15-add-ssl.sh /docker-entrypoint.d/15-add-ssl.sh
COPY nginxconf/98-check-data.sh /docker-entrypoint.d/98-check-data.sh
COPY nginxconf/99-short-path-link.sh /docker-entrypoint.d/99-short-path-links.sh

RUN chmod +x /docker-entrypoint.d/15-add-ssl.sh \
    && chmod +x /docker-entrypoint.d/99-short-path-links.sh \
    && chmod +x /docker-entrypoint.d/98-check-data.sh

RUN mkdir -p /usr/share/nginx/html/manifests/$TAG \
    && mkdir -p /usr/share/nginx/html/plugin/$TAG \
    && mkdir -p /usr/share/nginx/html/configs/$TAG \
    && mkdir -p /data \
    && mkdir -p /var/run/ssl

RUN mv /usr/share/nginx/html/temp/manifests/* /usr/share/nginx/html/manifests/$TAG/ \
    && mv /usr/share/nginx/html/temp/configs/$TAG/* /usr/share/nginx/html/configs/$TAG/ \
    && rm -r /usr/share/nginx/html/temp/manifests /usr/share/nginx/html/temp/configs/ \
    && mv /usr/share/nginx/html/temp/* /usr/share/nginx/html/plugin/$TAG/

RUN rm /etc/nginx/conf.d/default.conf /etc/nginx/nginx.conf \
    && chgrp -R 0 \
        /usr/share/nginx/html \
        /etc/nginx/conf.d \
        /etc/nginx/templates \
        /var/log/nginx \
        /var/cache/nginx \
    && chmod -R g+rwX \
        /usr/share/nginx/html \
        /etc/nginx/conf.d \
        /etc/nginx/templates \
        /var/log/nginx \
        /var/cache/nginx \
    && touch /var/run/nginx.pid \
    && chgrp -R 0 \
        /var/run/ssl \
        /var/run/nginx.pid \
        /etc/nginx/templates \
        /data \
    && chmod -R g+rwX \
        /var/run/ssl \
        /var/run/nginx.pid \
        /etc/nginx/templates \
        /data

COPY nginxconf/nginx.conf /etc/nginx/nginx.conf

USER 1001:0

EXPOSE 8080

CMD ["nginx","-g","daemon off;"]
