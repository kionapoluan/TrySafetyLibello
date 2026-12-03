<?php
// Cegah dimuat dua kali
if (!defined('LIBELLO_INC_PROFILE')) {
define('LIBELLO_INC_PROFILE', true);
/**
 * includes/profile.php — fitur "My Profile" v30
 *   • foto profil + banner (upload, crop, reposisi, atau pilih gaya bawaan)
 *   • frame avatar yang terbuka sesuai level pembaca
 *   • level & XP pembaca, badge (bisa di-pin), tipe pembaca (dari genre)
 *   • target baca tahunan, heatmap aktivitas + streak
 * Semua statistik dihitung dari tabel yang sudah ada (pinjam, sudah_dibaca, reviews, dst.),
 * jadi satu-satunya perubahan DB adalah beberapa kolom baru di `users` (dibuat otomatis).
 */
require_once __DIR__ . '/functions.php';

define('PROFILE_DIR', dirname(__DIR__) . '/uploads/profile/');

function pf_h($s): string { return htmlspecialchars((string)$s, ENT_QUOTES, 'UTF-8'); }

/* ════════════════════════ SKEMA ════════════════════════ */

function profile_ensure_schema(PDO $pdo): void {
    static $done = false;
    if ($done) return;
    $cols = [
        'bio'           => 'TEXT NULL',
        'avatar'        => 'VARCHAR(255) NULL',
        'banner'        => 'VARCHAR(255) NULL',
        'banner_preset' => "VARCHAR(20) NOT NULL DEFAULT 'library'",
        'banner_pos'    => 'TINYINT UNSIGNED NOT NULL DEFAULT 50',
        'avatar_frame'  => "VARCHAR(20) NOT NULL DEFAULT 'classic'",
        'status_emoji'  => 'VARCHAR(16) NULL',
        'status_text'   => 'VARCHAR(80) NULL',
        'fav_quote'     => 'VARCHAR(220) NULL',
        'quote_by'      => 'VARCHAR(60) NULL',
        'reading_goal'  => 'SMALLINT UNSIGNED NOT NULL DEFAULT 12',
        'pinned_badges' => 'VARCHAR(80) NULL',
    ];
    try {
        $st = $pdo->prepare("SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users'");
        $st->execute();
        $have = array_map('strtolower', $st->fetchAll(PDO::FETCH_COLUMN));
        foreach ($cols as $c => $def) {
            if (!in_array($c, $have, true)) db_add_column($pdo, 'users', $c, $def);
        }
    } catch (Throwable $e) { /* abaikan; halaman tetap jalan dengan nilai default */ }
    $done = true;
}

function profile_get_user(PDO $pdo, int $uid): array {
    $st = $pdo->prepare("SELECT * FROM users WHERE id = ?");
    $st->execute([$uid]);
    $u = $st->fetch(PDO::FETCH_ASSOC) ?: [];
    $defaults = ['bio' => '', 'avatar' => '', 'banner' => '', 'banner_preset' => 'library', 'banner_pos' => 50,
        'avatar_frame' => 'classic', 'status_emoji' => '', 'status_text' => '', 'fav_quote' => '', 'quote_by' => '',
        'reading_goal' => 12, 'pinned_badges' => ''];
    foreach ($defaults as $k => $v) if (!array_key_exists($k, $u) || $u[$k] === null) $u[$k] = $v;
    return $u;
}

/* ════════════════════════ KATALOG: banner, frame, level ════════════════════════ */

/** key => [nama, gradient CSS, pola overlay] */
function profile_presets(): array {
    return [
        'library'   => ['Cozy library',   'linear-gradient(135deg,#3F1628 0%,#5E233C 48%,#886945 100%)', 'spines'],
        'midnight'  => ['Midnight reader','linear-gradient(160deg,#10172b 0%,#26335c 55%,#4a5a8f 100%)', 'stars'],
        'botanic'   => ['Botanical',      'linear-gradient(135deg,#2e3526 0%,#525844 50%,#a8a874 100%)', 'dots'],
        'sunset'    => ['Golden hour',    'linear-gradient(135deg,#e9a35f 0%,#c4506f 52%,#5E233C 100%)', 'lines'],
        'ocean'     => ['Ink and sea',    'linear-gradient(135deg,#0b3d4a 0%,#2a7f8e 55%,#9ed3cf 100%)', 'spines'],
        'sakura'    => ['Sakura',         'linear-gradient(135deg,#f2c9d3 0%,#c98aa2 50%,#6b2d48 100%)', 'dots'],
        'parchment' => ['Old parchment',  'linear-gradient(135deg,#8c6c43 0%,#CDBF98 55%,#f1e8cc 100%)', 'lines'],
        'nightshift'=> ['Night shift',    'linear-gradient(135deg,#1a0b2e 0%,#5b2a86 55%,#e0457b 100%)', 'grid'],
    ];
}

/** key => [nama, level minimal] */
function profile_frames(): array {
    return [
        'classic' => ['Classic', 1],
        'gold'    => ['Brass',   3],
        'rose'    => ['Rose',    4],
        'laurel'  => ['Laurel',  6],
        'aurora'  => ['Aurora',  8],
        'legend'  => ['Legend', 10],
    ];
}

/** [XP minimal, gelar] — indeks + 1 = level */
function profile_levels(): array {
    return [
        [0,'Newcomer'], [30,'Page turner'], [80,'Bookworm'], [150,'Shelf explorer'], [250,'Story seeker'],
        [400,'Literary scholar'], [600,'Book sage'], [850,'Library guardian'], [1200,'Grand archivist'], [1600,'Libello legend'],
    ];
}

function profile_level_info(int $xp): array {
    $lv = profile_levels(); $n = count($lv); $idx = 0;
    for ($i = 0; $i < $n; $i++) if ($xp >= $lv[$i][0]) $idx = $i;
    $floor = $lv[$idx][0];
    $next  = ($idx + 1 < $n) ? $lv[$idx + 1][0] : null;
    return [
        'level'      => $idx + 1,
        'title'      => $lv[$idx][1],
        'xp'         => $xp,
        'next'       => $next,
        'next_title' => $next === null ? null : $lv[$idx + 1][1],
        'to_next'    => $next === null ? 0 : $next - $xp,
        'pct'        => $next === null ? 100 : (int)max(0, min(100, round(($xp - $floor) / ($next - $floor) * 100))),
        'max'        => $next === null,
    ];
}

/* ════════════════════════ STATISTIK ════════════════════════ */

function profile_stats(PDO $pdo, array $user, int $aid): array {
    $uid = (int)$user['id']; $uname = (string)($user['username'] ?? '');
    try { reviews_ensure_schema($pdo); } catch (Throwable $e) {}

    $s = [];
    $s['loans']    = fetch_column_safe($pdo, "SELECT COUNT(*) FROM pinjam WHERE anggota_id=?", [$aid]);
    $s['returned'] = fetch_column_safe($pdo, "SELECT COUNT(*) FROM pinjam WHERE anggota_id=? AND status='dikembalikan'", [$aid]);
    $s['overdue']  = fetch_column_safe($pdo, "SELECT COUNT(*) FROM pinjam WHERE anggota_id=? AND status='dipinjam' AND tgl_kembali < CURDATE()", [$aid]);
    $s['finished'] = fetch_column_safe($pdo, "SELECT COUNT(*) FROM sudah_dibaca WHERE anggota_id=?", [$aid]);
    // buku unik yang pernah dipinjam ATAU ditandai selesai (sama dengan cara level hewan dihitung)
    $s['read']     = fetch_column_safe($pdo, "SELECT COUNT(*) FROM buku b
                        WHERE b.id IN (SELECT buku_id FROM pinjam WHERE anggota_id=?)
                           OR b.id IN (SELECT buku_id FROM sudah_dibaca WHERE anggota_id=?)", [$aid, $aid]);
    $rv = fetch_all_safe($pdo, "SELECT COUNT(*) AS n, COALESCE(AVG(rating),0) AS a FROM reviews WHERE user_id=?", [$uid]);
    $s['reviews']    = (int)($rv[0]['n'] ?? 0);
    $s['avg_rating'] = round((float)($rv[0]['a'] ?? 0), 1);
    $s['favorites']  = fetch_column_safe($pdo, "SELECT COUNT(*) FROM favorit_buku WHERE user_id=?", [$uid]);
    $s['wishlist']   = fetch_column_safe($pdo, "SELECT COUNT(*) FROM mau_dibaca WHERE anggota_id=?", [$aid]);
    $s['pets']       = fetch_column_safe($pdo, "SELECT COUNT(*) FROM pets WHERE user_id=?", [$uid]);
    $s['fines']      = fetch_column_safe($pdo, "SELECT COUNT(*) FROM denda d JOIN pinjam p ON p.id=d.pinjam_id WHERE p.anggota_id=?", [$aid]);

    // login: hari kunjungan, burung hantu / pagi
    $who = "(user_id=? OR username=?)";
    $s['visit_days'] = fetch_column_safe($pdo, "SELECT COUNT(DISTINCT DATE(login_time)) FROM login_history WHERE $who", [$uid, $uname]);
    $s['night']      = fetch_column_safe($pdo, "SELECT COUNT(*) FROM login_history WHERE $who AND HOUR(login_time) BETWEEN 0 AND 3", [$uid, $uname]);
    $s['early']      = fetch_column_safe($pdo, "SELECT COUNT(*) FROM login_history WHERE $who AND HOUR(login_time) BETWEEN 4 AND 6", [$uid, $uname]);

    // member sejak
    $ms = fetch_all_safe($pdo, "SELECT MIN(login_time) AS t FROM login_history WHERE $who", [$uid, $uname]);
    $t = $ms[0]['t'] ?? null;
    if (!$t) { $m2 = fetch_all_safe($pdo, "SELECT MIN(tgl_pinjam) AS t FROM pinjam WHERE anggota_id=?", [$aid]); $t = $m2[0]['t'] ?? null; }
    $s['member_since'] = $t ? date('M Y', strtotime($t)) : date('M Y');
    $s['member_days']  = $t ? max(0, (int)floor((time() - strtotime($t)) / 86400)) : 0;

    // target tahunan: buku yang SELESAI tahun ini (dikembalikan atau ditandai sudah dibaca)
    $s['year_done'] = fetch_column_safe($pdo, "SELECT COUNT(*) FROM (
            SELECT buku_id FROM pinjam WHERE anggota_id=? AND status='dikembalikan' AND YEAR(tgl_kembali)=YEAR(CURDATE())
            UNION
            SELECT buku_id FROM sudah_dibaca WHERE anggota_id=? AND YEAR(tgl_selesai)=YEAR(CURDATE())
        ) t", [$aid, $aid]);

    // genre
    $s['genres'] = fetch_all_safe($pdo, "SELECT k.nama, COUNT(*) AS c
        FROM (SELECT buku_id FROM pinjam WHERE anggota_id=? UNION SELECT buku_id FROM sudah_dibaca WHERE anggota_id=?) x
        JOIN buku b ON b.id = x.buku_id
        JOIN kategori k ON k.id = b.kategori_id
        GROUP BY k.id, k.nama ORDER BY c DESC, k.nama ASC", [$aid, $aid]);

    // aktivitas harian (±27 minggu): kunjungan, pinjam, kembali, selesai, ulasan
    $rows = fetch_all_safe($pdo, "SELECT d, COUNT(*) AS c FROM (
            SELECT DATE(login_time) AS d FROM login_history WHERE $who
            UNION ALL SELECT tgl_pinjam FROM pinjam WHERE anggota_id=?
            UNION ALL SELECT tgl_kembali FROM pinjam WHERE anggota_id=? AND status='dikembalikan' AND tgl_kembali IS NOT NULL
            UNION ALL SELECT tgl_selesai FROM sudah_dibaca WHERE anggota_id=? AND tgl_selesai IS NOT NULL
            UNION ALL SELECT DATE(created_at) FROM reviews WHERE user_id=?
        ) t WHERE d >= DATE_SUB(CURDATE(), INTERVAL 190 DAY) AND d <= CURDATE() GROUP BY d",
        [$uid, $uname, $aid, $aid, $aid, $uid]);
    $map = [];
    foreach ($rows as $r) if (!empty($r['d'])) $map[(string)$r['d']] = (int)$r['c'];
    $s['heat'] = $map;
    $s['streak'] = profile_streaks($map);
    return $s;
}

function profile_xp(array $s): int {
    return $s['read'] * 10 + $s['finished'] * 15 + $s['reviews'] * 10 + $s['favorites'] * 3
         + $s['pets'] * 5 + min($s['visit_days'], 40) * 2;
}

/** Streak hari aktif: berjalan (sampai hari ini/kemarin) dan terpanjang dalam rentang data. */
function profile_streaks(array $map): array {
    $dates = array_keys(array_filter($map));
    sort($dates);
    $longest = 0; $run = 0; $prev = null;
    foreach ($dates as $d) {
        if ($prev !== null && (new DateTime($prev))->diff(new DateTime($d))->days === 1) $run++; else $run = 1;
        if ($run > $longest) $longest = $run;
        $prev = $d;
    }
    $cur = 0;
    $day = new DateTime('today');
    if (empty($map[$day->format('Y-m-d')])) $day->modify('-1 day');   // hari ini belum aktif → streak masih hidup sampai kemarin
    while (!empty($map[$day->format('Y-m-d')])) { $cur++; $day->modify('-1 day'); }
    return ['current' => $cur, 'longest' => $longest, 'active_days' => count($dates)];
}

/** Grid heatmap [minggu][hari Sen..Min] */
function profile_heat_grid(array $map, int $weeks = 26): array {
    $today = new DateTime('today');
    $dow   = (int)$today->format('N');
    $start = (clone $today)->modify('-' . (($weeks - 1) * 7 + ($dow - 1)) . ' days');
    $grid = []; $max = 0;
    for ($w = 0; $w < $weeks; $w++) {
        for ($d = 0; $d < 7; $d++) {
            $dt = (clone $start)->modify('+' . ($w * 7 + $d) . ' days');
            $k = $dt->format('Y-m-d');
            $c = $map[$k] ?? 0;
            if ($c > $max) $max = $c;
            $grid[$w][$d] = ['date' => $k, 'label' => $dt->format('j M Y'), 'c' => $c, 'future' => $dt > $today];
        }
    }
    return ['grid' => $grid, 'max' => $max];
}

/* ════════════════════════ BADGE & TIPE PEMBACA ════════════════════════ */

function profile_badges(array $s): array {
    $b = [];
    $add = function (string $key, string $icon, string $name, string $desc, int $cur, int $goal) use (&$b) {
        $b[] = ['key' => $key, 'icon' => $icon, 'name' => $name, 'desc' => $desc,
                'got' => $cur >= $goal, 'cur' => min($cur, $goal), 'goal' => $goal];
    };
    $add('first',   '📖', 'First chapter',    'Borrow your first book',                   $s['loans'], 1);
    $add('worm',    '🐛', 'Bookworm',         'Read 5 different books',                   $s['read'], 5);
    $add('marathon','🏃', 'Marathon reader',  'Read 10 different books',                  $s['read'], 10);
    $add('finisher','✅', 'Finisher',         'Finish 3 books',                           max($s['finished'], $s['returned']), 3);
    $add('critic',  '✍️', 'Critic',           'Write your first review',                  $s['reviews'], 1);
    $add('topcrit', '🎭', 'Top critic',       'Write 5 reviews',                          $s['reviews'], 5);
    $add('hopper',  '🧭', 'Genre hopper',     'Read from 3 different genres',             count($s['genres']), 3);
    $add('collect', '⭐', 'Collector',        'Pick 5 favorite books',                    $s['favorites'], 5);
    $add('wish',    '🔖', 'Wishful reader',   'Add 3 books to your want-to-read list',    $s['wishlist'], 3);
    $add('pet',     '🐾', 'Pet parent',       'Adopt a pet in your living room',          $s['pets'], 1);
    $add('zoo',     '🦜', 'Zoo keeper',       'Adopt 3 pets',                             $s['pets'], 3);
    $add('ontime',  '⏰', 'Always on time',   'Return 3 books without a single fine',     $s['fines'] === 0 ? $s['returned'] : 0, 3);
    $add('owl',     '🦉', 'Night owl',        'Open Libello after midnight',              $s['night'], 1);
    $add('early',   '🐦', 'Early bird',       'Open Libello between 4 and 7 am',          $s['early'], 1);
    $add('loyal',   '🏅', 'Loyal member',     'Be a member for 30 days',                  $s['member_days'], 30);
    $add('fire',    '🔥', 'On fire',          'Stay active 3 days in a row',              $s['streak']['longest'], 3);
    $add('goal',    '🎯', 'Goal getter',      'Reach this year\'s reading goal',          $s['year_done'], max(1, (int)($s['goal'] ?? 12)));
    return $b;
}

function profile_archetype(array $genres): array {
    if (!$genres) return ['🧭', 'The explorer', 'Borrow a few books and your reader type will show up here.'];
    $top = strtolower((string)$genres[0]['nama']);
    $map = [
        'fantasi' => ['🧙', 'The wizard',        'You like worlds that run on their own rules, preferably with a map in the front pages.'],
        'sains'   => ['🔭', 'The curious mind',  'Facts, theories, and "wait, how does that work?" are your favorite plot twists.'],
        'fiksi'   => ['🌙', 'The dreamer',       'You read to live other lives, and you finish chapters at 2 am anyway.'],
        'sejarah' => ['⏳', 'The time traveler', 'You would rather hear what really happened, then argue about it.'],
        'self'    => ['🌱', 'The grower',        'Every book is a small experiment on becoming a slightly better you.'],
        'romance' => ['💌', 'The romantic',      'Slow burns, long letters, and a soft spot for the last page.'],
        'thiller' => ['🕵️', 'The detective',     'You are already guessing the culprit by chapter two.'],
        'thriller'=> ['🕵️', 'The detective',     'You are already guessing the culprit by chapter two.'],
        'horor'   => ['🕯️', 'The night wanderer','Lights off, one candle on, and a book that should not be read alone.'],
        'aksi'    => ['🧗', 'The adventurer',    'Give you a quest and a long weekend and you will be gone.'],
        'komik'   => ['💥', 'The panel hopper',  'Pictures, pacing, and perfect timing: you read the whole page at once.'],
    ];
    foreach ($map as $k => $v) if (strpos($top, $k) !== false) return $v;
    return ['📚', 'The all-rounder', 'No single shelf owns you. You follow the story, not the label.'];
}

/** Ringkasan sesuai target tahunan: sisa buku & tempo per bulan. */
function profile_goal_info(int $done, int $goal): array {
    $goal = max(1, $goal);
    $remaining = max(0, $goal - $done);
    $monthsLeft = 12 - (int)date('n') + 1;
    return [
        'done' => $done, 'goal' => $goal, 'remaining' => $remaining,
        'pct' => (int)min(100, round($done / $goal * 100)),
        'per_month' => $remaining > 0 ? (int)ceil($remaining / max(1, $monthsLeft)) : 0,
        'reached' => $done >= $goal,
        'year' => date('Y'),
    ];
}

/** Semua data profil sekaligus (dipakai halaman & API). */
function profile_overview(PDO $pdo, array $u): array {
    $aid = current_anggota_id($pdo);
    $s = profile_stats($pdo, $u, $aid);
    $s['goal'] = (int)$u['reading_goal'];
    $xp = profile_xp($s);
    return ['aid' => $aid, 's' => $s, 'xp' => $xp, 'lv' => profile_level_info($xp), 'badges' => profile_badges($s)];
}

/* ════════════════════════ SISI ADMIN ════════════════════════ */

/** anggota.id untuk sebuah baris users (admin melihat profil member tanpa sesi member). */
function profile_aid_for(PDO $pdo, array $u): int {
    return fetch_column_safe($pdo, "SELECT id FROM anggota WHERE username = ? LIMIT 1", [(string)($u['username'] ?? '')]);
}

/** Ringkasan profil member untuk halaman admin: foto, banner, frame, level, XP, status, dst. */
function profile_admin_card(PDO $pdo, array $u, string $root = '../'): array {
    $u   = profile_get_user($pdo, (int)$u['id']) ?: $u;
    $aid = profile_aid_for($pdo, $u);
    $s   = profile_stats($pdo, $u, $aid);
    $s['goal'] = (int)$u['reading_goal'];
    $xp  = profile_xp($s);
    $lv  = profile_level_info($xp);
    $frames  = profile_frames();
    $presets = profile_presets();
    $frame = (isset($frames[$u['avatar_frame']]) && $lv['level'] >= $frames[$u['avatar_frame']][1]) ? $u['avatar_frame'] : 'classic';
    $preset = isset($presets[$u['banner_preset']]) ? $u['banner_preset'] : 'library';
    $name = trim((string)($u['nama'] ?? '')) !== '' ? (string)$u['nama'] : (string)$u['username'];
    $last = fetch_all_safe($pdo, "SELECT MAX(login_time) AS t FROM login_history WHERE user_id=? OR username=?", [(int)$u['id'], (string)$u['username']]);
    return [
        'user' => $u, 'aid' => $aid, 's' => $s, 'xp' => $xp, 'lv' => $lv,
        'name' => $name, 'initials' => profile_initials($name),
        'frame' => $frame, 'gradient' => $presets[$preset][1],
        'avatar_url' => profile_url($u['avatar'], $root),
        'banner_url' => profile_url($u['banner'], $root),
        'banner_pos' => max(0, min(100, (int)$u['banner_pos'])),
        'badges' => profile_badges($s),
        'goal' => profile_goal_info($s['year_done'], (int)$u['reading_goal']),
        'arche' => profile_archetype($s['genres']),
        'last_login' => $last[0]['t'] ?? null,
    ];
}

/** CSS frame avatar + banner yang dipakai halaman admin (sama dengan halaman profil member). */
function profile_admin_css(): string {
    return '<style>
.av-ring{position:relative;flex:none;border-radius:50%;padding:4px;background:#fff;box-shadow:0 4px 12px rgba(63,22,40,.28)}
.av-inner{width:100%;height:100%;border-radius:50%;overflow:hidden;background:linear-gradient(135deg,#61263f,#886945);color:#fff;display:flex;align-items:center;justify-content:center;font:700 1.2rem "Playfair Display",serif}
.av-inner img{width:100%;height:100%;object-fit:cover;display:block}
.frame-classic{background:#fff}
.frame-gold{background:conic-gradient(from 200deg,#8a6a2b,#f3d98b,#b8892f,#fff1b8,#8a6a2b)}
.frame-rose{background:linear-gradient(135deg,#f7c6d0,#ab8c99 50%,#5E233C)}
.frame-laurel{background:repeating-conic-gradient(from 0deg,#525844 0 12deg,#8f9a6c 12deg 24deg)}
.frame-aurora{background:linear-gradient(120deg,#7ee8c8,#7aa2ff,#d28bff,#ff9ec4,#7ee8c8)}
.frame-legend{background:conic-gradient(from 0deg,#ffcf5a,#e0457b,#5E233C,#ffcf5a)}
.lv-pill{display:inline-block;background:#f0ebd9;color:#5E233C;border-radius:20px;padding:2px 10px;font-size:.7rem;font-weight:800}
</style>';
}

/** Hapus semua foto profil/banner milik member (dipakai saat member dihapus). */
function profile_delete_all_files(array $u): void {
    profile_delete_file($u['avatar'] ?? null);
    profile_delete_file($u['banner'] ?? null);
}

/* ════════════════════════ GAMBAR ════════════════════════ */

function profile_initials(string $name): string {
    $parts = array_values(array_filter(explode(' ', trim($name))));
    $out = '';
    foreach (array_slice($parts, 0, 2) as $w) $out .= function_exists('mb_substr') ? mb_substr($w, 0, 1) : substr($w, 0, 1);
    $out = $out === '' ? '?' : $out;
    return function_exists('mb_strtoupper') ? mb_strtoupper($out) : strtoupper($out);
}

function profile_url(?string $file, string $root): string {
    return $file ? $root . 'uploads/profile/' . rawurlencode(basename($file)) : '';
}

function profile_delete_file(?string $file): void {
    if (!$file) return;
    $f = basename($file);
    if (preg_match('/^(av|bn)_\d+_\d+_\d+\.(jpg|png|gif|webp)$/', $f) && is_file(PROFILE_DIR . $f)) @unlink(PROFILE_DIR . $f);
}

/**
 * Simpan foto profil / banner. Gambar dibaca ulang dengan GD (kalau ada) lalu disimpan sebagai JPEG,
 * jadi metadata & isi berbahaya terbuang. Avatar dipotong persegi (maks 512px), banner maks 1600px lebar.
 * Return [nama_file|null, pesan_error|null].
 */
function profile_save_image(array $file, string $kind, int $userId, ?string $old): array {
    if (empty($file['name'])) return [null, 'No file selected.'];
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) return [null, upload_error_message((int)$file['error'])];
    if ($file['size'] > 8 * 1048576) return [null, 'Image is too large (max 8 MB).'];
    $info = @getimagesize($file['tmp_name']);
    if ($info === false) return [null, 'That file is not a valid image.'];
    $type = $info[2];
    $exts = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_GIF => 'gif', IMAGETYPE_WEBP => 'webp'];
    if (!isset($exts[$type])) return [null, 'Use a JPG, PNG, WEBP, or GIF image.'];
    if (!is_dir(PROFILE_DIR) && !@mkdir(PROFILE_DIR, 0777, true)) return [null, 'Could not create the uploads/profile folder.'];
    // Folder dibuat/di-copy oleh user lain (mis. macOS) → Apache (daemon) tidak bisa menulis. Coba perbaiki otomatis.
    if (!is_writable(PROFILE_DIR)) {
        @chmod(PROFILE_DIR, 0777);
        clearstatcache(true, PROFILE_DIR);
        if (!is_writable(PROFILE_DIR)) {
            return [null, 'Folder uploads/profile is not writable by the web server. Run in Terminal: chmod -R 777 ' . PROFILE_DIR];
        }
    }

    $base = ($kind === 'avatar' ? 'av_' : 'bn_') . $userId . '_' . time() . '_' . mt_rand(100, 999);
    $loaders = [IMAGETYPE_JPEG => 'imagecreatefromjpeg', IMAGETYPE_PNG => 'imagecreatefrompng',
                IMAGETYPE_GIF => 'imagecreatefromgif', IMAGETYPE_WEBP => 'imagecreatefromwebp'];
    $fn = $loaders[$type];

    if (function_exists($fn) && function_exists('imagejpeg')) {
        $src = @$fn($file['tmp_name']);
        if ($src) {
            $sw = imagesx($src); $sh = imagesy($src);
            if ($kind === 'avatar') {
                $side = min($sw, $sh);
                $sx = (int)(($sw - $side) / 2); $sy = (int)(($sh - $side) / 2);
                $cw = $ch = $side; $tw = $th = min(512, $side);
            } else {
                $sx = $sy = 0; $cw = $sw; $ch = $sh;
                $scale = min(1, 1600 / $sw, 2400 / $sh);
                $tw = max(1, (int)round($sw * $scale)); $th = max(1, (int)round($sh * $scale));
            }
            $dst = imagecreatetruecolor($tw, $th);
            imagefill($dst, 0, 0, imagecolorallocate($dst, 255, 255, 255));
            imagecopyresampled($dst, $src, 0, 0, $sx, $sy, $tw, $th, $cw, $ch);
            $name = $base . '.jpg';
            $ok = @imagejpeg($dst, PROFILE_DIR . $name, 86);
            imagedestroy($src); imagedestroy($dst);
            if (!$ok) return [null, 'Failed to save the image (check write permission on uploads/profile).'];
            profile_delete_file($old);
            return [$name, null];
        }
    }
    // GD tidak tersedia → simpan apa adanya (tipe sudah divalidasi lewat getimagesize)
    $name = $base . '.' . $exts[$type];
    if (!@move_uploaded_file($file['tmp_name'], PROFILE_DIR . $name)) return [null, 'Failed to save the image (check write permission on uploads/profile).'];
    profile_delete_file($old);
    return [$name, null];
}

/* ════════════════════════ CSRF ════════════════════════ */

function profile_csrf(): string {
    if (session_status() === PHP_SESSION_NONE) session_start();
    if (empty($_SESSION['profile_csrf'])) $_SESSION['profile_csrf'] = bin2hex(random_bytes(16));
    return $_SESSION['profile_csrf'];
}

function profile_csrf_ok(): bool {
    $t = $_POST['csrf'] ?? ($_SERVER['HTTP_X_CSRF_TOKEN'] ?? '');
    return is_string($t) && $t !== '' && hash_equals(profile_csrf(), $t);
}

} // end guard LIBELLO_INC_PROFILE
