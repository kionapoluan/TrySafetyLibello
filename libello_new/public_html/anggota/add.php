<?php
require_once '../includes/auth_admin.php';
require_once '../db.php';

$page_title = 'Add Member';
$menu = 'anggota';
$errors = [];

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $name  = trim($_POST['name'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $role  = $_POST['role'] ?? 'user';

    if (!$name) $errors[] = 'Name is required.';
    if ($email && !filter_var($email, FILTER_VALIDATE_EMAIL)) $errors[] = 'Invalid email format.';

    if (empty($errors)) {
        $stmt = $pdo->prepare("INSERT INTO users (name, email, phone, role) VALUES (?,?,?,?)");
        $stmt->execute([$name, $email ?: null, $phone ?: null, $role]);
        header("Location: index.php?message=Member successfully added");
        exit;
    }
}

require_once '../includes/header_admin.php';
?>

<div class="row justify-content-center">
<div class="col-md-5">
<div class="card">
    <div class="card-header"><strong>Add Member</strong></div>
    <div class="card-body">
        <?php foreach ($errors as $e): ?>
        <div class="alert alert-danger"><?= $e ?></div>
        <?php endforeach; ?>

        <form method="POST">
            <div class="mb-3">
                <label class="form-label">Full Name *</label>
                <input type="text" name="name" class="form-control"
                       value="<?= htmlspecialchars($_POST['name'] ?? '', ENT_QUOTES) ?>" required>
            </div>
            <div class="mb-3">
                <label class="form-label">Email</label>
                <input type="email" name="email" class="form-control"
                       value="<?= htmlspecialchars($_POST['email'] ?? '', ENT_QUOTES) ?>">
            </div>
            <div class="mb-3">
                <label class="form-label">Phone</label>
                <input type="text" name="phone" class="form-control"
                       value="<?= htmlspecialchars($_POST['phone'] ?? '', ENT_QUOTES) ?>">
            </div>
            <div class="mb-4">
                <label class="form-label">Role</label>
                <select name="role" class="form-select">
                    <option value="user" <?= ($_POST['role'] ?? '') === 'user' ? 'selected' : '' ?>>User</option>
                    <option value="admin" <?= ($_POST['role'] ?? '') === 'admin' ? 'selected' : '' ?>>Admin</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">Save</button>
            <a href="index.php" class="btn btn-secondary">Cancel</a>
        </form>
    </div>
</div>
</div>
</div>

<?php require_once '../includes/footer.php'; ?>
