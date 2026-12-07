<?php
// backend/api/auth.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = isset($_GET['action']) ? $_GET['action'] : '';

$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(
        false,
        'Database MySQL belum terhubung. Pastikan service MySQL di XAMPP sudah dijalankan.',
        null,
        503
    );
}

function normalizePhoneDigits($value) {
    return preg_replace('/[^0-9]/', '', $value ?? '');
}

function generateUniqueUsername($conn, $base) {
    $cleaned = strtolower(trim($base));
    $cleaned = preg_replace('/[^a-z0-9._-]/', '', $cleaned);
    if ($cleaned === '') {
        $cleaned = 'user';
    }
    $candidate = $cleaned;
    $counter = 1;
    $check = $conn->prepare("SELECT id FROM users WHERE LOWER(username) = :u LIMIT 1");
    while (true) {
        $check->execute([':u' => $candidate]);
        if (!$check->fetch()) {
            return $candidate;
        }
        $candidate = $cleaned . '_' . $counter;
        $counter++;
    }
}

function formatUserPayload($user) {
    return [
        'id' => $user['id'],
        'username' => $user['username'],
        'email' => $user['email'],
        'namaLengkap' => $user['nama_lengkap'],
        'noTelp' => $user['no_telp'],
        'password' => '',
        'foto' => $user['foto'],
        'level' => $user['level'],
        'role' => $user['role'],
        'status' => $user['status'],
        'driverId' => $user['driver_id'] !== null ? (int)$user['driver_id'] : null,
    ];
}

if ($method === 'POST') {
    $input = json_decode(file_get_contents('php://input'), true) ?? [];

    if ($action === 'register') {
        $nama = trim($input['namaLengkap'] ?? '');
        $email = strtolower(trim($input['email'] ?? ''));
        $noTelp = trim($input['noTelp'] ?? '');
        $password = trim($input['password'] ?? '');
        $explicitUsername = strtolower(trim($input['username'] ?? ''));
        $role = strtolower(trim($input['role'] ?? 'user'));
        if (!in_array($role, ['user', 'driver', 'admin'], true)) {
            $role = 'user';
        }

        if ($nama === '' || $email === '' || $password === '') {
            sendJsonResponse(false, 'Semua kolom wajib diisi.', null, 400);
        }

        if ($explicitUsername !== '') {
            $uStmt = $conn->prepare("SELECT id FROM users WHERE LOWER(username) = :u LIMIT 1");
            $uStmt->execute([':u' => $explicitUsername]);
            if ($uStmt->fetch()) {
                sendJsonResponse(
                    false,
                    'Username "' . $explicitUsername . '" sudah digunakan. Silakan pilih username lain.',
                    null,
                    409
                );
            }
        }

        $eStmt = $conn->prepare("SELECT id FROM users WHERE LOWER(email) = :email LIMIT 1");
        $eStmt->execute([':email' => $email]);
        if ($eStmt->fetch()) {
            sendJsonResponse(false, 'Email sudah terdaftar. Silakan login.', null, 409);
        }

        $phoneDigits = normalizePhoneDigits($noTelp);
        if ($phoneDigits !== '') {
            $allPhones = $conn->query("SELECT id, no_telp FROM users")->fetchAll();
            foreach ($allPhones as $row) {
                if (normalizePhoneDigits($row['no_telp']) === $phoneDigits) {
                    sendJsonResponse(false, 'Nomor telepon sudah terdaftar. Silakan login.', null, 409);
                }
            }
        }

        $userId = 'usr-' . round(microtime(true) * 1000);
        $finalUsername = $explicitUsername !== ''
            ? $explicitUsername
            : generateUniqueUsername($conn, explode('@', $email)[0]);

        $driverId = null;
        if ($role === 'driver') {
            $noSim = trim($input['noSim'] ?? '');
            if ($noSim === '') {
                $noSim = 'SIM A & B1 Umum';
            }
            $dStmt = $conn->prepare(
                "INSERT INTO drivers (nama, jenis_kelamin, tempat_lahir, tanggal_lahir, alamat, keterangan, foto, rating, total_perjalanan, tersedia, status_ketersediaan, no_hp, no_sim, user_id, is_aktif)
                 VALUES (:nama, 'Laki-laki', 'Indonesia', '1995-01-01', 'Mitra Pengemudi TripRent', 'Mitra pengemudi resmi terdaftar melalui aplikasi TripRent.', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80', 5.00, 0, 1, 'Tersedia', :noHp, :noSim, :uid, 1)"
            );
            $dStmt->execute([
                ':nama' => $nama,
                ':noHp' => $noTelp,
                ':noSim' => $noSim,
                ':uid' => $userId,
            ]);
            $driverId = (int)$conn->lastInsertId();
        }

        $level = $role === 'admin' ? 'Administrator' : ($role === 'driver' ? 'Mitra Supir' : 'Member Baru');
        $insert = $conn->prepare(
            "INSERT INTO users (id, username, email, password, nama_lengkap, no_telp, foto, level, role, status, driver_id)
             VALUES (:id, :username, :email, :password, :nama, :noTelp, NULL, :level, :role, 'aktif', :driverId)"
        );
        $insert->execute([
            ':id' => $userId,
            ':username' => $finalUsername,
            ':email' => $email,
            ':password' => $password,
            ':nama' => $nama,
            ':noTelp' => $noTelp,
            ':level' => $level,
            ':role' => $role,
            ':driverId' => $driverId,
        ]);

        $userRow = $conn->prepare("SELECT * FROM users WHERE id = :id LIMIT 1");
        $userRow->execute([':id' => $userId]);
        $created = $userRow->fetch();

        sendJsonResponse(true, 'Pendaftaran berhasil! Silakan masuk dengan akun yang baru dibuat.', [
            'user' => formatUserPayload($created),
            'token' => $role . ':' . $userId,
        ]);
    } else if ($action === 'update_photo') {
        $authUser = requireRole();
        $targetId = $input['userId'] ?? $authUser['user_id'];
        $foto = isset($input['foto']) ? trim((string)$input['foto']) : null;
        if ($foto === '') {
            $foto = null;
        }
        $stmt = $conn->prepare("UPDATE users SET foto = :foto WHERE id = :id");
        $stmt->execute([':foto' => $foto, ':id' => $targetId]);
        sendJsonResponse(true, 'Foto profil berhasil diperbarui.', ['foto' => $foto]);
    } else {
        // Login (email, username, nomor HP, atau nama lengkap)
        $identifier = trim($input['identifier'] ?? '');
        $password = trim($input['password'] ?? '');

        if ($identifier === '' || $password === '') {
            sendJsonResponse(false, 'Email/username dan kata sandi wajib diisi.', null, 400);
        }

        $cleanId = strtolower($identifier);
        $cleanDigits = normalizePhoneDigits($identifier);

        $allUsers = $conn->query("SELECT * FROM users")->fetchAll();
        $exactCandidates = [];
        $nameCandidates = [];

        foreach ($allUsers as $u) {
            $emailMatch = strtolower(trim($u['email'])) === $cleanId;
            $usernameMatch = trim($u['username']) !== '' && strtolower(trim($u['username'])) === $cleanId;
            $phoneDigits = normalizePhoneDigits($u['no_telp']);
            $phoneMatch = $cleanDigits !== '' && $phoneDigits !== '' && $phoneDigits === $cleanDigits;

            if ($emailMatch || $usernameMatch || $phoneMatch) {
                $exactCandidates[] = $u;
            } else if (strtolower(trim($u['nama_lengkap'])) === $cleanId) {
                $nameCandidates[] = $u;
            }
        }

        $candidates = !empty($exactCandidates) ? $exactCandidates : $nameCandidates;
        if (empty($candidates)) {
            sendJsonResponse(false, 'Akun dengan email, username, atau nomor HP tersebut tidak ditemukan.', null, 404);
        }

        $matchedUser = $candidates[0];
        foreach ($candidates as $cand) {
            if (trim($cand['password']) === $password) {
                $matchedUser = $cand;
                break;
            }
        }

        if (strtolower((string)$matchedUser['status']) === 'nonaktif') {
            sendJsonResponse(false, 'Akun Anda berstatus nonaktif. Silakan hubungi Administrator.', null, 403);
        }

        if (trim($matchedUser['password']) !== $password) {
            sendJsonResponse(false, 'Kata sandi yang Anda masukkan salah.', null, 401);
        }

        sendJsonResponse(true, 'Selamat datang kembali, ' . $matchedUser['nama_lengkap'] . '!', [
            'user' => formatUserPayload($matchedUser),
            'token' => $matchedUser['role'] . ':' . $matchedUser['id'],
        ]);
    }
} else {
    sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
