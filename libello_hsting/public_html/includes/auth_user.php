<?php
@ini_set('display_errors', '1');
error_reporting(E_ALL & ~E_DEPRECATED);
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
// Jangan logout kalau session masih ada user_id atau username
if (empty($_SESSION['role']) || $_SESSION['role'] !== 'user') {
    // Cek apakah ada session alternatif
    if (!empty($_SESSION['user_id']) && empty($_SESSION['role'])) {
        $_SESSION['role'] = 'user';
    } else {
        require_once __DIR__ . '/path.php';
        $prefix = libello_root_prefix();
        header("Location: " . $prefix . "login.php");
        exit;
    }
}
