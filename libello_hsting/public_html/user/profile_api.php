<?php
/**
 * user/profile_api.php — aksi AJAX untuk My Profile (JSON).
 * POST + token CSRF. Aksi: upload_avatar, remove_avatar, upload_banner, remove_banner,
 *                          set_banner_pos, set_preset, set_frame, save_pins
 */
require_once '../includes/auth_user.php';
require_once '../db.php';
require_once '../includes/profile.php';

@ini_set('display_errors', '0');   // jangan merusak JSON dengan notice/warning HTML
header('Content-Type: application/json; charset=utf-8');

function pf_out(array $d, int $code = 200): void {
    http_response_code($code);
    echo json_encode($d, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') pf_out(['ok' => false, 'error' => 'POST only.'], 405);
if ($m = post_overflow_message()) pf_out(['ok' => false, 'error' => $m], 413);
if (!profile_csrf_ok()) pf_out(['ok' => false, 'error' => 'Your session expired. Reload the page and try again.'], 403);

try {
    $uid = current_user_id($pdo);
    if ($uid <= 0) pf_out(['ok' => false, 'error' => 'Not signed in.'], 401);
    profile_ensure_schema($pdo);
    $u = profile_get_user($pdo, $uid);
    $action = (string)($_POST['action'] ?? '');
    $root = '../';

    switch ($action) {

        case 'upload_avatar':
            [$name, $err] = profile_save_image($_FILES['avatar'] ?? [], 'avatar', $uid, $u['avatar']);
            if ($err) pf_out(['ok' => false, 'error' => $err], 422);
            $pdo->prepare("UPDATE users SET avatar=? WHERE id=?")->execute([$name, $uid]);
            pf_out(['ok' => true, 'url' => profile_url($name, $root)]);

        case 'remove_avatar':
            profile_delete_file($u['avatar']);
            $pdo->prepare("UPDATE users SET avatar=NULL WHERE id=?")->execute([$uid]);
            pf_out(['ok' => true]);

        case 'upload_banner':
            [$name, $err] = profile_save_image($_FILES['banner'] ?? [], 'banner', $uid, $u['banner']);
            if ($err) pf_out(['ok' => false, 'error' => $err], 422);
            $pdo->prepare("UPDATE users SET banner=?, banner_pos=50 WHERE id=?")->execute([$name, $uid]);
            pf_out(['ok' => true, 'url' => profile_url($name, $root)]);

        case 'remove_banner':
            profile_delete_file($u['banner']);
            $pdo->prepare("UPDATE users SET banner=NULL, banner_pos=50 WHERE id=?")->execute([$uid]);
            pf_out(['ok' => true]);

        case 'set_banner_pos':
            $pos = max(0, min(100, (int)($_POST['pos'] ?? 50)));
            $pdo->prepare("UPDATE users SET banner_pos=? WHERE id=?")->execute([$pos, $uid]);
            pf_out(['ok' => true, 'pos' => $pos]);

        case 'set_preset':
            $key = (string)($_POST['preset'] ?? '');
            $presets = profile_presets();
            if (!isset($presets[$key])) pf_out(['ok' => false, 'error' => 'Unknown banner style.'], 422);
            profile_delete_file($u['banner']);   // gaya bawaan menggantikan foto banner
            $pdo->prepare("UPDATE users SET banner_preset=?, banner=NULL, banner_pos=50 WHERE id=?")->execute([$key, $uid]);
            pf_out(['ok' => true, 'preset' => $key]);

        case 'set_frame':
            $key = (string)($_POST['frame'] ?? '');
            $frames = profile_frames();
            if (!isset($frames[$key])) pf_out(['ok' => false, 'error' => 'Unknown frame.'], 422);
            $ov = profile_overview($pdo, $u);
            if ($ov['lv']['level'] < $frames[$key][1]) {
                pf_out(['ok' => false, 'error' => 'Reach level ' . $frames[$key][1] . ' to unlock the ' . $frames[$key][0] . ' frame.'], 403);
            }
            $pdo->prepare("UPDATE users SET avatar_frame=? WHERE id=?")->execute([$key, $uid]);
            pf_out(['ok' => true, 'frame' => $key]);

        case 'save_pins':
            $want = array_values(array_unique(array_filter(array_map('strval', (array)($_POST['pins'] ?? [])))));
            $ov = profile_overview($pdo, $u);
            $unlocked = [];
            foreach ($ov['badges'] as $b) if ($b['got']) $unlocked[] = $b['key'];
            $keep = array_slice(array_values(array_intersect($want, $unlocked)), 0, 3);
            $pdo->prepare("UPDATE users SET pinned_badges=? WHERE id=?")->execute([implode(',', $keep), $uid]);
            pf_out(['ok' => true, 'pins' => $keep]);

        default:
            pf_out(['ok' => false, 'error' => 'Unknown action.'], 400);
    }
} catch (Throwable $e) {
    pf_out(['ok' => false, 'error' => db_error_text($e)], 500);
}
