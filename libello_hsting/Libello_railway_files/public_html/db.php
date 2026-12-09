<?php
/**
 * Database Configuration & Connection
 * Credentials are loaded from .env.php (excluded from version control)
 */

// Load environment configuration
$env_file = __DIR__ . '/.env.php';
if (!file_exists($env_file)) {
    die("Error: .env.php file not found. Please create it from .env.example");
}
require_once $env_file;

// Mode development: tampilkan error PHP di layar (bukan HTTP 500 kosong)
if (defined('APP_DEBUG') && APP_DEBUG) {
    @ini_set('display_errors', '1');
    @ini_set('display_startup_errors', '1');
    error_reporting(E_ALL & ~E_DEPRECATED);
}

try {
    // Create PDO connection with credentials from .env.php
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";port=" . (defined('DB_PORT') ? DB_PORT : 3306) . ";dbname=" . DB_NAME . ";charset=utf8mb4",
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
            PDO::MYSQL_ATTR_INIT_COMMAND => "SET time_zone = '+07:00'",  // WIB, supaya CURDATE()/NOW() sama dengan PHP
        ]
    );
} catch (PDOException $e) {
    // Log error securely (don't expose sensitive info in production)
    $debug = (defined('APP_DEBUG') && APP_DEBUG) ? $e->getMessage() : 'Database connection failed';
    die("Error: " . $debug);
}