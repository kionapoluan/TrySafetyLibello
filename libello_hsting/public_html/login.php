<?php
// 1. Set durasi session (1 hari = 86400 detik)
ini_set('session.gc_maxlifetime', 86400);
session_set_cookie_params(86400);

session_start();
require_once 'db.php';

// 2. CEK STATUS: Kalau sudah login, jangan kasih akses ke page ini
if (isset($_SESSION['role'])) {
    $target = ($_SESSION['role'] === 'admin') ? 'index_admin.php' : 'index_user.php';
    header("Location: $target");
    exit;
}

if(isset($_POST['login'])){
    $username = $_POST['username'];
    $password = $_POST['password'];

    // Data Admin Hardcoded
    $admins = [
        'Kezia'     => ['password' => 'kezia123',     'id' => 1],
        'Stephanie' => ['password' => 'stephanie123', 'id' => 2],
        'Naila'     => ['password' => 'naila123',     'id' => 3],
        'Ahmad'     => ['password' => 'ahmad123',     'id' => 4]
    ];

    // --- PROSES LOGIN ADMIN ---
    if (isset($admins[$username]) && $password === $admins[$username]['password']) {
        $_SESSION['role']     = 'admin';
        $_SESSION['username'] = $username;
        $_SESSION['admin_id'] = $admins[$username]['id'];

        // Simpan History (Optional)
        try {
            $stmtH = $pdo->prepare("INSERT INTO login_history (user_id, username, role, login_time, ip_address, user_agent) VALUES (?, ?, ?, NOW(), ?, ?)");
            $stmtH->execute([$admins[$username]['id'], $username, 'admin', $_SERVER['REMOTE_ADDR'] ?? 'unknown', $_SERVER['HTTP_USER_AGENT'] ?? 'unknown']);
        } catch (Exception $e) {}

        header("Location: index_admin.php");
        exit;
    }

    // --- PROSES LOGIN USER (DATABASE) ---
    $stmt = $pdo->prepare("SELECT * FROM users WHERE username = ? OR email = ?");
    $stmt->execute([$username, $username]);
    $data = $stmt->fetch(PDO::FETCH_ASSOC);

    // Cek password hash atau plain text (fallback)
    if ($data && (password_verify($password, $data['password']) || $password === $data['password'])) {
        $_SESSION['role']     = $data['role'] ?? 'user';
        $_SESSION['user_id']  = $data['id'];
        $_SESSION['username'] = $data['username'];
        $_SESSION['name']     = $data['nama'] ?? $data['username'];

        try {
            $stmtH = $pdo->prepare("INSERT INTO login_history (user_id, username, role, login_time, ip_address, user_agent) VALUES (?, ?, ?, NOW(), ?, ?)");
            $stmtH->execute([$data['id'], $data['username'], $_SESSION['role'], $_SERVER['REMOTE_ADDR'] ?? 'unknown', $_SERVER['HTTP_USER_AGENT'] ?? 'unknown']);
        } catch (Exception $e) {}

        $target = ($_SESSION['role'] === 'admin') ? 'index_admin.php' : 'index_user.php';
        header("Location: $target");
        exit;
    }

    $error = "Wrong username or password!";
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - Libello Library</title>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600;700&family=Lato:wght@300;400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="assets/auth.css">
</head>
<body>
<div class="auth">
    <?php $stage_title = 'Where every book is a quiet garden.'; include __DIR__ . '/includes/auth_stage.php'; ?>

    <main class="panel">
        <div class="card">
            <h2>Welcome back</h2>
            <p class="sub">Sign in to continue to your library.</p>

            <?php if (!empty($_GET['registered'])): ?>
                <div class="msg ok">✅ <span>Registration successful<?= !empty($_GET['u']) ? ', username: <strong>' . htmlspecialchars($_GET['u']) . '</strong>' : '' ?>. Please sign in.</span></div>
            <?php endif; ?>
            <?php if (isset($error)): ?>
                <div class="msg err">⚠️ <span><?= htmlspecialchars($error) ?></span></div>
            <?php endif; ?>

            <form method="POST" autocomplete="on">
                <div class="field">
                    <input type="text" id="u" name="username" placeholder=" " value="<?= htmlspecialchars($_POST['username'] ?? ($_GET['u'] ?? '')) ?>" required autofocus autocomplete="username">
                    <label for="u">Username or email</label>
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/></svg>
                </div>
                <div class="field">
                    <input type="password" id="p" name="password" placeholder=" " required autocomplete="current-password">
                    <label for="p">Password</label>
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 018 0v3"/></svg>
                    <button type="button" class="eye" aria-label="Show password"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg></button>
                </div>
                <div class="hint">⇪ Caps Lock is on</div>
                <button type="submit" name="login" class="btn" data-label="Sign In" data-loading="Signing in…">Sign In</button>
            </form>

            <p class="alt">New to Libello? <a href="register.php">Create an account</a></p>
        </div>
        <div class="foot">&copy; <?= date('Y') ?> Libello Team</div>
    </main>
</div>
<script src="assets/auth.js"></script>
</body>
</html>
