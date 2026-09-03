FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    php-fpm php-mysql php-curl php-gd php-intl php-mbstring \
    php-soap php-xml php-xmlrpc php-zip php-imagick php-common \
    && rm -rf /var/lib/apt/lists/*

RUN cd /tmp \
    curl -O https://wordpress.org/latest.tar.gz \
    tar -xzf latest.tar.gz -C /var/www/ 
    
ENTRYPOINT ["entrypoint.sh"]