<?php
// auth_admin.php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
if (!isset($_SESSION['role']) || $_SESSION['role'] !== 'admin') {
        require_once __DIR__ . '/path.php';
        $prefix = libello_root_prefix();
    header("Location: " . $prefix . "login.php");
    exit;
}
