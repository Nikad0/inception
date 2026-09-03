#!/bin/bash
set -e #safety net return non-zero error in case of failing and stop

mkdir -p /etc/nginx/ssl/
openssl req -x509 -newkey rsa:4096 -keyout /etc/nginx/ssl/key.pem -out /etc/nginx/ssl/cert.pem -sha256 -days 3650 -nodes -subj "/CN=${DOMAIN_NAME}"

exec nginx -g "daemon off;"