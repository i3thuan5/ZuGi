FROM nginx:1.31.10-alpine@sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae

RUN sed -i 's/worker_connections.*;$/worker_connections  10240;/' /etc/nginx/nginx.conf \
    && grep -q 'worker_connections  10240;' /etc/nginx/nginx.conf \
    && echo 'worker_rlimit_nofile 20480;' >> /etc/nginx/nginx.conf

RUN sed -i 's|include /etc/nginx/conf.d/\*\.conf;|include /etc/nginx/zugi.d/*.conf; &|' /etc/nginx/nginx.conf \
    && grep -q 'include /etc/nginx/zugi.d/\*\.conf; include /etc/nginx/conf.d/\*\.conf;' /etc/nginx/nginx.conf

COPY zugi.d/ /etc/nginx/zugi.d/
COPY vhost.d/ /etc/nginx/vhost.d/
COPY maintenance/ /usr/share/nginx/maintenance/
COPY network_internal.conf /etc/nginx/network_internal.conf
