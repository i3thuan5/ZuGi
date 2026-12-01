FROM nginxproxy/nginx-proxy:1.11.8-alpine@sha256:d2223998c0d7556a7f1a7cddfca5acd181635e0aae4ea574540785cc304f81c9
RUN { \
      echo 'server_tokens off;'; \
      echo 'client_max_body_size 1G;'; \
      echo 'proxy_read_timeout 600s;'; \
      echo 'proxy_busy_buffers_size 64k;'; \
      echo 'proxy_buffers 4 64k;'; \
      echo 'proxy_buffer_size 32k;'; \
    } > /etc/nginx/conf.d/my_proxy.conf
