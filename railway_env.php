<?php
/**
 * Konfigurasi Libello untuk Railway.
 * Nilai diambil dari Environment Variables Railway (bukan ditulis di file).
 */
$h = getenv('MYSQLHOST') ?: getenv('DB_HOST') ?: 'localhost';
$p = getenv('MYSQLPORT') ?: '3306';

// db.php menyusun "host=" . DB_HOST, jadi port disisipkan lewat trik ini
define('DB_HOST', $h . ';port=' . $p);
define('DB_NAME', getenv('MYSQLDATABASE') ?: getenv('DB_NAME') ?: 'railway');
define('DB_USER', getenv('MYSQLUSER')     ?: getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('MYSQLPASSWORD') ?: getenv('DB_PASS') ?: '');

define('APP_ENV', 'production');
define('APP_DEBUG', false); // ubah ke true sementara kalau perlu melihat error
