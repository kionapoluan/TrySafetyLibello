<?php
require_once '../includes/auth_admin.php';
require_once '../db.php';
require_once '../includes/functions.php';
require_once '../includes/notifications.php';

$id = $_GET['id'] ?? null;
if (!$id) { header("Location: index.php"); exit; }

$stmt = $pdo->prepare("
    SELECT p.*, b.judul AS judul_buku, a.nama AS nama_anggota
    FROM pinjam p
    JOIN buku b ON p.buku_id = b.id
    LEFT JOIN anggota a ON p.anggota_id = a.id
    WHERE p.id = ?
");
$stmt->execute([$id]);
$pinjam = $stmt->fetch();

if (!$pinjam) { header("Location: index.php"); exit; }

if ($pinjam['status'] === 'dikembalikan') {
    header("Location: index.php?error=Book has already been returned");
    exit;
}

try {
    $pdo->beginTransaction();

    $pdo->prepare("UPDATE pinjam SET tgl_kembali = ?, status = 'dikembalikan' WHERE id = ? AND status = 'dipinjam'")
        ->execute([date('Y-m-d'), $id]);
    $pdo->prepare("UPDATE buku SET stok = stok + 1 WHERE id = ?")
        ->execute([$pinjam['buku_id']]);

    // Delete reminder yg terkait peminjaman ini (bersihkan notif lama)
    try {
        $pdo->prepare("
            DELETE FROM announcements
            WHERE anggota_id = ?
              AND reminder_date IS NOT NULL
              AND isi LIKE ?
        ")->execute([$pinjam['anggota_id'], '%' . $pinjam['judul_buku'] . '%']);
    } catch(Exception $e){}

    $pdo->commit();
    mark_sudah_dibaca($pdo, (int)$pinjam['anggota_id'], (int)$pinjam['buku_id']); // otomatis ditandai sudah dibaca
    notif_loan_event($pdo, 'book_returned', (int)$id); // beri tahu member (+ efek suara di sisi member)
    header("Location: index.php?message=Book returned successfully");
} catch (PDOException $e) {
    $pdo->rollBack();
    header("Location: index.php?error=" . urlencode($e->getMessage()));
}
exit;
