<?php
// backend/api/drivers.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatDriverPayload($d) {
    return [
        'id' => (int)$d['id'],
        'nama' => $d['nama'],
        'jenisKelamin' => $d['jenis_kelamin'],
        'tempatLahir' => $d['tempat_lahir'],
        'tanggalLahir' => $d['tanggal_lahir'],
        'alamat' => $d['alamat'],
        'keterangan' => $d['keterangan'],
        'foto' => $d['foto'],
        'rating' => (float)$d['rating'],
        'totalPerjalanan' => (int)$d['total_perjalanan'],
        'tersedia' => (int)$d['tersedia'] === 1,
        'statusKetersediaan' => $d['status_ketersediaan'],
        'noHp' => $d['no_hp'],
        'noSim' => $d['no_sim'],
        'userId' => $d['user_id'],
        'isAktif' => (int)$d['is_aktif'] === 1,
    ];
}

switch ($method) {
    case 'GET':
        $stmt = $conn->query("SELECT * FROM drivers ORDER BY id ASC");
        $drivers = array_map('formatDriverPayload', $stmt->fetchAll());
        sendJsonResponse(true, 'Data supir berhasil dimuat.', $drivers);
        break;

    case 'POST':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $nama = trim($input['nama'] ?? '');
        if ($nama === '') {
            sendJsonResponse(false, 'Nama supir wajib diisi.', null, 400);
        }

        $userId = null;
        $username = strtolower(trim($input['username'] ?? ''));
        $password = trim($input['password'] ?? '');
        $noHp = $input['noHp'] ?? '';
        $foto = $input['foto'] ?? '';

        $stmt = $conn->prepare(
            "INSERT INTO drivers (nama, jenis_kelamin, tempat_lahir, tanggal_lahir, alamat, keterangan, foto, rating, total_perjalanan, tersedia, status_ketersediaan, no_hp, no_sim, user_id, is_aktif)
             VALUES (:nama, :jk, :tempat, :tgl, :alamat, :keterangan, :foto, 5.00, 0, 1, 'Tersedia', :noHp, :noSim, NULL, 1)"
        );
        $stmt->execute([
            ':nama' => $nama,
            ':jk' => $input['jenisKelamin'] ?? 'Laki-laki',
            ':tempat' => $input['tempatLahir'] ?? 'Padang',
            ':tgl' => $input['tanggalLahir'] ?? '1990-01-01',
            ':alamat' => $input['alamat'] ?? 'Padang',
            ':keterangan' => $input['keterangan'] ?? '',
            ':foto' => $foto,
            ':noHp' => $noHp,
            ':noSim' => $input['noSim'] ?? 'SIM A & B1 Umum',
        ]);
        $driverId = (int)$conn->lastInsertId();

        if ($username !== '' && $password !== '') {
            $userId = 'driver-usr-' . $driverId . '-' . round(microtime(true) * 1000);
            $email = $username . '@triprent.com';
            $uStmt = $conn->prepare(
                "INSERT INTO users (id, username, email, password, nama_lengkap, no_telp, foto, level, role, status, driver_id)
                 VALUES (:id, :username, :email, :password, :nama, :noTelp, :foto, 'Mitra Supir', 'driver', 'aktif', :did)"
            );
            $uStmt->execute([
                ':id' => $userId,
                ':username' => $username,
                ':email' => $email,
                ':password' => $password,
                ':nama' => $nama,
                ':noTelp' => $noHp,
                ':foto' => $foto !== '' ? $foto : null,
                ':did' => $driverId,
            ]);
            $conn->prepare("UPDATE drivers SET user_id = :uid WHERE id = :did")
                ->execute([':uid' => $userId, ':did' => $driverId]);
        }

        sendJsonResponse(true, 'Supir berhasil didaftarkan.', [
            'driverId' => $driverId,
            'userId' => $userId,
        ]);
        break;

    case 'PUT':
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $driverId = $input['id'] ?? null;
        if (!$driverId) {
            sendJsonResponse(false, 'ID supir diperlukan.', null, 400);
        }

        if (isset($input['statusKetersediaan'])) {
            requireRole(['admin', 'driver']);
            $status = $input['statusKetersediaan'];
            $tersedia = ($status === 'Tersedia') ? 1 : 0;
            $stmt = $conn->prepare("UPDATE drivers SET status_ketersediaan = :status, tersedia = :tersedia WHERE id = :id");
            $stmt->execute([':status' => $status, ':tersedia' => $tersedia, ':id' => $driverId]);
            sendJsonResponse(true, 'Status ketersediaan supir diperbarui menjadi: ' . $status);
        } else if (!empty($input['toggleAktif'])) {
            requireRole(['admin']);
            $stmt = $conn->prepare("UPDATE drivers SET is_aktif = NOT is_aktif WHERE id = :id");
            $stmt->execute([':id' => $driverId]);
            sendJsonResponse(true, 'Status aktif supir diperbarui.');
        } else {
            requireRole(['admin']);
            $stmt = $conn->prepare(
                "UPDATE drivers SET nama = :nama, jenis_kelamin = :jk, tempat_lahir = :tempat, tanggal_lahir = :tgl, alamat = :alamat, keterangan = :keterangan, no_hp = :noHp, no_sim = :noSim, foto = :foto WHERE id = :id"
            );
            $stmt->execute([
                ':id' => $driverId,
                ':nama' => $input['nama'],
                ':jk' => $input['jenisKelamin'] ?? 'Laki-laki',
                ':tempat' => $input['tempatLahir'] ?? 'Padang',
                ':tgl' => $input['tanggalLahir'] ?? '1990-01-01',
                ':alamat' => $input['alamat'] ?? '',
                ':keterangan' => $input['keterangan'] ?? '',
                ':noHp' => $input['noHp'] ?? '',
                ':noSim' => $input['noSim'] ?? 'SIM A & B1 Umum',
                ':foto' => $input['foto'] ?? '',
            ]);
            // Sinkronkan juga ke tabel users yang terhubung
            $uStmt = $conn->prepare("UPDATE users SET nama_lengkap = :nama, no_telp = :noTelp, foto = :foto WHERE driver_id = :did");
            $uStmt->execute([
                ':nama' => $input['nama'],
                ':noTelp' => $input['noHp'] ?? '',
                ':foto' => !empty($input['foto']) ? $input['foto'] : null,
                ':did' => $driverId,
            ]);
            sendJsonResponse(true, 'Data supir berhasil diperbarui.');
        }
        break;

    case 'DELETE':
        requireRole(['admin']);
        $id = $_GET['id'] ?? null;
        if (!$id) {
            sendJsonResponse(false, 'ID supir diperlukan.', null, 400);
        }
        $conn->prepare("DELETE FROM users WHERE driver_id = :did")->execute([':did' => $id]);
        $stmt = $conn->prepare("DELETE FROM drivers WHERE id = :id");
        $stmt->execute([':id' => $id]);
        sendJsonResponse(true, 'Supir berhasil dihapus.');
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
