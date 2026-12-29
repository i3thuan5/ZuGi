FROM nginx:1.31.11-alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8

RUN sed -i 's/worker_connections.*;$/worker_connections  10240;/' /etc/nginx/nginx.conf \
    && grep -q 'worker_connections  10240;' /etc/nginx/nginx.conf \
    && echo 'worker_rlimit_nofile 20480;' >> /etc/nginx/nginx.conf

RUN sed -i 's|include /etc/nginx/conf.d/\*\.conf;|include /etc/nginx/zugi.d/*.conf; &|' /etc/nginx/nginx.conf \
    && grep -q 'include /etc/nginx/zugi.d/\*\.conf; include /etc/nginx/conf.d/\*\.conf;' /etc/nginx/nginx.conf

COPY zugi.d/ /etc/nginx/zugi.d/
COPY vhost.d/ /etc/nginx/vhost.d/
COPY maintenance/ /usr/share/nginx/maintenance/
COPY network_internal.conf /etc/nginx/network_internal.conf
