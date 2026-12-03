<?php
require_once 'includes/auth_admin.php';
require_once 'db.php';
require_once 'includes/functions.php';

$page_title = 'Announcement List';
$menu = 'announcement';
$ROOT = '';

// Pastikan kolom announcements lengkap (kompatibel MySQL 8 & MariaDB)
try { announcements_ensure_schema($pdo); } catch (Throwable $e) {}

// Handle delete
if (isset($_GET['delete'])) {
    // Delete foto file if exists
    $ann = $pdo->prepare("SELECT foto FROM announcements WHERE id=? AND anggota_id IS NULL");
    $ann->execute([(int)$_GET['delete']]);
    $row = $ann->fetch();
    if ($row && $row['foto'] && file_exists(__DIR__ . '/' . $row['foto'])) {
        @unlink(__DIR__ . '/' . $row['foto']);
    }
    $pdo->prepare("DELETE FROM announcements WHERE id=? AND anggota_id IS NULL")->execute([(int)$_GET['delete']]);
    header("Location: announcement_list.php?msg=Announcement deleted");
    exit;
}

$msg = $_GET['msg'] ?? '';
$announcements = $pdo->query("SELECT * FROM announcements WHERE anggota_id IS NULL ORDER BY created_at DESC")->fetchAll();

require_once 'includes/header_admin.php';
?>

<?php if ($msg): ?>
<div class="alert alert-success alert-dismissible fade show" role="alert">
  <?= htmlspecialchars($msg) ?>
  <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<?php endif; ?>

<div class="card shadow-sm">
  <div class="card-header d-flex justify-content-between align-items-center" class="coklat-header">
    <div><span>📢</span> <strong>Library Announcements</strong>
      <small class="opacity-75 ms-2">(shown to all members)</small></div>
    <a href="announcement_add.php" class="btn btn-sm btn-warning fw-bold">+ Add Announcement</a>
  </div>
  <div class="card-body p-0">
    <?php if (empty($announcements)): ?>
      <p class="text-muted p-4">No announcements yet.</p>
    <?php else: ?>
      <ul class="list-group list-group-flush">
        <?php foreach ($announcements as $a): ?>
        <li class="list-group-item">
          <div class="d-flex justify-content-between align-items-start gap-3">
            <?php if (!empty($a['foto'])): ?>
            <div class="flex-shrink-0">
              <img src="<?= htmlspecialchars($a['foto']) ?>" alt="photo"
                   style="width:90px;height:65px;object-fit:cover;border-radius:8px;border:1px solid #e7dbe0;"
                   onerror="this.style.display='none'">
            </div>
            <?php endif; ?>
            <div class="flex-grow-1">
              <div class="fw-bold"><?= htmlspecialchars($a['judul'] ?? $a['title'] ?? '(untitled)') ?></div>
              <div class="text-muted small mt-1"><?= nl2br(htmlspecialchars($a['isi'] ?? $a['content'] ?? '')) ?></div>
              <div class="text-muted" style="font-size:.75rem;margin-top:4px">
                📅 <?= date('d M Y H:i', strtotime($a['created_at'])) ?>
              </div>
            </div>
            <a href="announcement_list.php?delete=<?= $a['id'] ?>"
               class="btn btn-sm btn-outline-danger flex-shrink-0 align-self-start"
               onclick="return confirm('Delete this announcement?')">🗑</a>
          </div>
        </li>
        <?php endforeach; ?>
      </ul>
    <?php endif; ?>
  </div>
</div>

<?php require_once 'includes/footer.php'; ?>
