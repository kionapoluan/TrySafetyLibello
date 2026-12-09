#!/bin/sh
set -e

# Railway memberi port lewat variabel PORT; Apache harus mendengarkan di port itu
PORT="${PORT:-80}"
sed -i "s/^Listen .*/Listen ${PORT}/" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:[0-9]*>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# Folder uploads (Volume Railway di-mount ke /var/www/html/uploads).
# Kalau Volume masih kosong, isi dengan gambar bawaan repo.
UP=/var/www/html/uploads
mkdir -p "$UP"
if [ -z "$(ls -A "$UP" 2>/dev/null | grep -v '^\.' )" ]; then
  cp -a /opt/uploads-seed/. "$UP"/ 2>/dev/null || true
fi
for d in profile payment payment_proof covers announcements; do mkdir -p "$UP/$d"; done
chown -R www-data:www-data "$UP"
chmod -R 775 "$UP"

exec "$@"
