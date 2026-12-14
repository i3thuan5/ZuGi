FROM nginxproxy/nginx-proxy:1.11.9-alpine@sha256:02b7d3cf3d97b456ed44ffb36fb7e55d5f0a6636acb0ad8dc7e7d6b5c486bb6c
RUN { \
      echo 'server_tokens off;'; \
      echo 'client_max_body_size 1G;'; \
      echo 'proxy_read_timeout 600s;'; \
      echo 'proxy_busy_buffers_size 64k;'; \
      echo 'proxy_buffers 4 64k;'; \
      echo 'proxy_buffer_size 32k;'; \
    } > /etc/nginx/conf.d/my_proxy.conf
