FROM php:8.3-apache

# Ekstensi PHP untuk MySQL (PDO dipakai di db.php)
RUN docker-php-ext-install pdo pdo_mysql mysqli \
    && a2enmod rewrite headers \
    && sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

WORKDIR /var/www/html

# Isi folder public_html milik repo -> root web server
COPY libello_hsting/public_html/ /var/www/html/

# Buat .env.php di dalam image (file berawalan titik sering tidak ikut ke GitHub)
COPY railway_env.php /var/www/html/.env.php

# Script start: Apache harus listen di port yang diberikan Railway ($PORT)
RUN printf '#!/bin/sh\n\
PORT="${PORT:-8080}"\n\
sed -i "s/Listen 80/Listen ${PORT}/" /etc/apache2/ports.conf\n\
sed -i "s/<VirtualHost \\*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf\n\
mkdir -p /var/www/html/uploads/profile /var/www/html/uploads/payment /var/www/html/uploads/covers /var/www/html/uploads/announcements\n\
chown -R www-data:www-data /var/www/html/uploads\n\
exec apache2-foreground\n' > /usr/local/bin/start.sh \
    && chmod +x /usr/local/bin/start.sh

CMD ["/usr/local/bin/start.sh"]
