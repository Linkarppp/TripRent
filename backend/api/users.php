<?php
// backend/api/users.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatUserRow($u) {
    return [
        'id' => $u['id'],
        'username' => $u['username'],
        'email' => $u['email'],
        'namaLengkap' => $u['nama_lengkap'],
        'noTelp' => $u['no_telp'],
        'password' => '',
        'foto' => $u['foto'],
        'level' => $u['level'],
        'role' => $u['role'],
        'status' => $u['status'],
        'driverId' => $u['driver_id'] !== null ? (int)$u['driver_id'] : null,
    ];
}

switch ($method) {
    case 'GET':
        requireRole(['admin']);
        $stmt = $conn->query("SELECT id, username, email, nama_lengkap, no_telp, foto, level, role, status, driver_id FROM users ORDER BY created_at DESC");
        $users = array_map('formatUserRow', $stmt->fetchAll());
        sendJsonResponse(true, 'Data pengguna berhasil dimuat.', $users);
        break;

    case 'POST':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $userId = trim($input['id'] ?? '');
        if ($userId === '') {
            $userId = 'usr-' . round(microtime(true) * 1000);
        }
        $username = strtolower(trim($input['username'] ?? ''));
        $email = strtolower(trim($input['email'] ?? ''));
        if ($username === '' && $email !== '') {
            $username = explode('@', $email)[0];
        }
        $stmt = $conn->prepare(
            "INSERT INTO users (id, username, email, password, nama_lengkap, no_telp, foto, level, role, status, driver_id)
             VALUES (:id, :username, :email, :password, :nama, :noTelp, :foto, :level, :role, :status, :driverId)"
        );
        $stmt->execute([
            ':id' => $userId,
            ':username' => $username,
            ':email' => $email,
            ':password' => $input['password'] ?? 'password123',
            ':nama' => $input['namaLengkap'] ?? '',
            ':noTelp' => $input['noTelp'] ?? '',
            ':foto' => !empty($input['foto']) ? $input['foto'] : null,
            ':level' => $input['level'] ?? 'Member',
            ':role' => $input['role'] ?? 'user',
            ':status' => $input['status'] ?? 'aktif',
            ':driverId' => $input['driverId'] ?? null,
        ]);
        sendJsonResponse(true, 'Pengguna berhasil ditambahkan.', ['id' => $userId]);
        break;

    case 'PUT':
        $authUser = requireRole();
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $userId = $input['id'] ?? $authUser['user_id'];
        if (!$userId) {
            sendJsonResponse(false, 'ID pengguna diperlukan.', null, 400);
        }

        // User biasa hanya boleh mengubah profilnya sendiri (misal foto)
        if ($authUser['role'] !== 'admin' && $authUser['user_id'] !== $userId) {
            sendJsonResponse(false, 'Akses ditolak.', null, 403);
        }

        if (!empty($input['toggleStatus'])) {
            requireRole(['admin']);
            $stmt = $conn->prepare("UPDATE users SET status = IF(status = 'aktif', 'nonaktif', 'aktif') WHERE id = :id");
            $stmt->execute([':id' => $userId]);
            sendJsonResponse(true, 'Status akun pengguna berhasil diubah.');
        } else if (array_key_exists('foto', $input) && !isset($input['namaLengkap'])) {
            $foto = !empty($input['foto']) ? trim((string)$input['foto']) : null;
            $stmt = $conn->prepare("UPDATE users SET foto = :foto WHERE id = :id");
            $stmt->execute([':foto' => $foto, ':id' => $userId]);
            sendJsonResponse(true, 'Foto profil berhasil diperbarui.');
        } else {
            requireRole(['admin']);
            $stmt = $conn->prepare(
                "UPDATE users SET nama_lengkap = :nama, email = :email, username = :username, no_telp = :noTelp, role = :role, level = :level, status = :status WHERE id = :id"
            );
            $stmt->execute([
                ':id' => $userId,
                ':nama' => $input['namaLengkap'],
                ':email' => strtolower(trim($input['email'])),
                ':username' => strtolower(trim($input['username'])),
                ':noTelp' => $input['noTelp'],
                ':role' => $input['role'],
                ':level' => $input['level'] ?? 'Member',
                ':status' => $input['status'] ?? 'aktif',
            ]);
            sendJsonResponse(true, 'Data pengguna berhasil diperbarui.');
        }
        break;

    case 'DELETE':
        requireRole(['admin']);
        $id = $_GET['id'] ?? null;
        if (!$id) {
            sendJsonResponse(false, 'ID pengguna diperlukan.', null, 400);
        }
        $stmt = $conn->prepare("DELETE FROM users WHERE id = :id");
        $stmt->execute([':id' => $id]);
        sendJsonResponse(true, 'Akun pengguna berhasil dihapus.');
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
