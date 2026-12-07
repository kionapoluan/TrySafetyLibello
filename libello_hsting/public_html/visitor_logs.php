<?php
require_once 'includes/auth_admin.php';
require_once 'db.php';

$page_title = 'Visitor Logs';
$menu = 'visitor_logs';

// Pastikan tabel login_history ada
try {
    $pdo->exec("CREATE TABLE IF NOT EXISTS login_history (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT DEFAULT NULL,
        username VARCHAR(100) NOT NULL,
        role VARCHAR(20) DEFAULT 'user',
        login_time DATETIME DEFAULT CURRENT_TIMESTAMP,
        ip_address VARCHAR(50) DEFAULT NULL,
        user_agent TEXT DEFAULT NULL
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
    $pdo->exec("ALTER TABLE login_history ADD COLUMN IF NOT EXISTS user_agent TEXT DEFAULT NULL");
} catch(Exception $e){}

// Filter
$filter_role = $_GET['role'] ?? '';
$filter_user = trim($_GET['username'] ?? '');
$where = [];
$params = [];
if ($filter_role) { $where[] = "role = ?"; $params[] = $filter_role; }
if ($filter_user) { $where[] = "username LIKE ?"; $params[] = "%$filter_user%"; }
$whereSQL = $where ? "WHERE " . implode(" AND ", $where) : "";

$total = $pdo->prepare("SELECT COUNT(*) FROM login_history $whereSQL");
$total->execute($params);
$total = (int)$total->fetchColumn();

$visitor_logs = $pdo->prepare("
    SELECT id, username, role, login_time, ip_address, user_agent
    FROM login_history
    $whereSQL
    ORDER BY login_time DESC
    LIMIT 200
");
$visitor_logs->execute($params);
$visitor_logs = $visitor_logs->fetchAll();

require_once 'includes/header_admin.php';
?>

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h5 class="mb-0">📋 Visitor Logs</h5>
        <small class="text-muted">Admin & member login history — automatically recorded on every login</small>
    </div>
    <span class="badge bg-dark">Total: <?= $total ?> records</span>
</div>

<!-- Filter -->
<div class="card mb-3 shadow-sm">
  <div class="card-body py-2">
    <form method="GET" class="d-flex gap-2 align-items-end flex-wrap">
      <div>
        <label class="form-label mb-0 small fw-bold">Role</label>
        <select name="role" class="form-select form-select-sm">
          <option value="">All</option>
          <option value="admin" <?= $filter_role=='admin'?'selected':'' ?>>Admin</option>
          <option value="user" <?= $filter_role=='user'?'selected':'' ?>>User</option>
        </select>
      </div>
      <div>
        <label class="form-label mb-0 small fw-bold">Username</label>
        <input type="text" name="username" class="form-control form-control-sm" value="<?= htmlspecialchars($filter_user) ?>" placeholder="Search username...">
      </div>
      <button type="submit" class="btn btn-sm btn-primary">🔍 Filter</button>
      <a href="visitor_logs.php" class="btn btn-sm btn-outline-secondary">Reset</a>
    </form>
  </div>
</div>

<div class="card shadow-sm mb-4">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0 align-middle">
                <thead class="table-dark">
                    <tr>
                        <th>#</th>
                        <th>Username</th>
                        <th>Role</th>
                        <th>Login Time</th>
                        <th>IP Address</th>
                        <th>Device / Browser</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (!empty($visitor_logs)): ?>
                        <?php foreach ($visitor_logs as $i => $log): ?>
                            <?php
                            // Parse user agent ringkas
                            $ua = $log['user_agent'] ?? '';
                            $device = '—';
                            if ($ua) {
                                if (preg_match('/(iPhone|iPad|Android|Mobile)/i', $ua, $m)) {
                                    $device = '📱 ' . $m[1];
                                } elseif (stripos($ua, 'Windows') !== false) {
                                    $device = '🖥️ Windows';
                                } elseif (stripos($ua, 'Mac') !== false) {
                                    $device = '🍎 Mac';
                                } elseif (stripos($ua, 'Linux') !== false) {
                                    $device = '🐧 Linux';
                                } else {
                                    $device = '💻 Desktop';
                                }
                                // Browser
                                if (preg_match('/(Chrome|Firefox|Safari|Edge|Opera)\/[\d.]+/i', $ua, $mb)) {
                                    $device .= ' · ' . $mb[1];
                                }
                            }
                            $roleColor = $log['role'] === 'admin' ? 'bg-primary' : 'bg-success';
                            ?>
                            <tr>
                                <td class="text-muted small"><?= $i+1 ?></td>
                                <td><strong><?= htmlspecialchars($log['username']) ?></strong></td>
                                <td><span class="badge <?= $roleColor ?>"><?= htmlspecialchars($log['role']) ?></span></td>
                                <td><?= date('d/m/Y H:i:s', strtotime($log['login_time'])) ?></td>
                                <td class="text-muted small"><?= htmlspecialchars($log['ip_address'] ?? '—') ?></td>
                                <td class="small text-muted" title="<?= htmlspecialchars($ua) ?>"><?= htmlspecialchars($device) ?></td>
                            </tr>
                        <?php endforeach; ?>
                    <?php else: ?>
                        <tr>
                            <td colspan="6" class="text-center text-muted py-4">
                                📭 No history yet login.
                            </td>
                        </tr>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>

<?php require_once 'includes/footer.php'; ?>
