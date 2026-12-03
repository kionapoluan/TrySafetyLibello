<?php
/**
 * Konfigurasi produksi Libello — ISI 3 BARIS DB_ DI BAWAH sesuai database dari hosting.
 * Di cPanel biasanya nama DB & user berawalan username hosting, contoh: akunku_libello
 */
define('DB_HOST', 'localhost');
define('DB_NAME', 'GANTI_NAMA_DATABASE');
define('DB_USER', 'GANTI_USER_DATABASE');
define('DB_PASS', 'GANTI_PASSWORD_DATABASE');

define('APP_ENV', 'production');
define('APP_DEBUG', false);
