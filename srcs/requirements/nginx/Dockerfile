FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssl nginx \
    && rm -rf /var/lib/apt/lists/*

COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
EXPOSE 443

COPY conf/nginx.conf /etc/nginx/nginx.conf

ENTRYPOINT ["entrypoint.sh"]