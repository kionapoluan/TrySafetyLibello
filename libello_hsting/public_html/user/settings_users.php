<?php
require_once '../includes/auth_user.php';
require_once '../db.php';

$page_title = 'User Settings';
$menu = 'settings';

require_once '../includes/header_user.php';

$user_id = $_SESSION['user_id'];
$error   = '';
$success = '';

// Get user data
$stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
$stmt->execute([$user_id]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);

// Handle update
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name     = trim($_POST['name']);
    $password = $_POST['password'] ?? '';

    if ($name === '') {
        $error = 'Name cannot be empty.';
    } else {
        // Update name
        $stmt = $pdo->prepare("UPDATE users SET name=? WHERE id=?");
        $stmt->execute([$name, $user_id]);
        $_SESSION['name'] = $name;

        // Update password if provided
        if ($password !== '') {
            $hashed = password_hash($password, PASSWORD_DEFAULT);
            $stmt = $pdo->prepare("UPDATE users SET password=? WHERE id=?");
            $stmt->execute([$hashed, $user_id]);
        }

        $success = 'Settings updated successfully.';
    }
}

?>

<div class="card">
    <div class="card-header"><strong>User Settings</strong></div>
    <div class="card-body">
        <?php if ($error): ?>
            <div class="alert alert-danger"><?= htmlspecialchars($error) ?></div>
        <?php elseif ($success): ?>
            <div class="alert alert-success"><?= htmlspecialchars($success) ?></div>
        <?php endif; ?>

        <form method="POST">
            <div class="mb-3">
                <label class="form-label">Full Name</label>
                <input type="text" name="name" class="form-control"
                       value="<?= htmlspecialchars($user['name'] ?? $user['username']) ?>" required>
            </div>
            <div class="mb-3">
                <label class="form-label">Username</label>
                <input type="text" class="form-control" value="<?= htmlspecialchars($user['username']) ?>" disabled>
            </div>
            <div class="mb-3">
                <label class="form-label">New Password (optional)</label>
                <input type="password" name="password" class="form-control" placeholder="Fill in if you want to change password">
            </div>
            <button type="submit" class="btn btn-primary">Save Changes</button>
        </form>
    </div>
</div>

<?php require_once '../includes/footer.php'; ?>
