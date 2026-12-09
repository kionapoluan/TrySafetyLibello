FROM php:8.3-apache

# Ekstensi yang dipakai Libello: PDO MySQL dan GD (resize foto profil / bukti bayar)
RUN apt-get update \
 && apt-get install -y --no-install-recommends libjpeg-dev libpng-dev libwebp-dev \
 && docker-php-ext-configure gd --with-jpeg --with-webp \
 && docker-php-ext-install -j"$(nproc)" pdo_mysql gd \
 && a2enmod rewrite headers \
 && rm -rf /var/lib/apt/lists/*

# .htaccess dipakai aplikasi (blokir .env/.sql, larang PHP di uploads), jadi AllowOverride harus All
RUN printf '<Directory /var/www/html>\n    AllowOverride All\n    Require all granted\n</Directory>\nServerName localhost\n' \
    > /etc/apache2/conf-available/libello.conf \
 && a2enconf libello

COPY railway/php.ini /usr/local/etc/php/conf.d/libello.ini
COPY public_html/ /var/www/html/

# Simpan isi uploads bawaan repo; akan disalin ke Volume saat pertama jalan
RUN mkdir -p /opt/uploads-seed && cp -a /var/www/html/uploads/. /opt/uploads-seed/

COPY railway/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["apache2-foreground"]
