<?php
// backend/api/maintenance.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatMaintenancePayload($m) {
    return [
        'id' => (int)$m['id'],
        'carId' => (int)$m['car_id'],
        'carName' => $m['car_name'],
        'titikLokasi' => $m['titik_lokasi'],
        'ruteKoridor' => $m['rute_koridor'],
        'kmInterval' => (int)$m['km_interval'],
        'itemPengecekan' => $m['item_pengecekan'],
        'jadwalBerikutnya' => $m['jadwal_berikutnya'],
        'terakhirDicek' => $m['terakhir_dicek'] ? date('c', strtotime($m['terakhir_dicek'])) : null,
        'status' => $m['status'],
        'petugas' => $m['petugas'],
        'catatan' => $m['catatan'] ?? '',
    ];
}

switch ($method) {
    case 'GET':
        requireRole(['admin', 'driver']);
        $stmt = $conn->query("SELECT * FROM car_maintenance ORDER BY id DESC");
        $rows = array_map('formatMaintenancePayload', $stmt->fetchAll());
        sendJsonResponse(true, 'Data pemeliharaan mobil berhasil dimuat.', $rows);
        break;

    case 'POST':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $carId = (int)($input['carId'] ?? 0);
        $titik = trim($input['titikLokasi'] ?? '');
        if ($carId <= 0 || $titik === '') {
            sendJsonResponse(false, 'Mobil dan titik lokasi pengecekan wajib diisi.', null, 400);
        }

        $jadwal = isset($input['jadwalBerikutnya'])
            ? substr((string)$input['jadwalBerikutnya'], 0, 10)
            : date('Y-m-d');
        $terakhir = !empty($input['terakhirDicek'])
            ? date('Y-m-d H:i:s', strtotime((string)$input['terakhirDicek']))
            : null;

        $stmt = $conn->prepare(
            "INSERT INTO car_maintenance (car_id, car_name, titik_lokasi, rute_koridor, km_interval, item_pengecekan, jadwal_berikutnya, terakhir_dicek, status, petugas, catatan)
             VALUES (:cid, :cname, :titik, :rute, :km, :items, :jadwal, :terakhir, :status, :petugas, :catatan)"
        );
        $stmt->execute([
            ':cid' => $carId,
            ':cname' => $input['carName'] ?? 'Armada TripRent',
            ':titik' => $titik,
            ':rute' => $input['ruteKoridor'] ?? 'Rute Operasional',
            ':km' => (int)($input['kmInterval'] ?? 5000),
            ':items' => $input['itemPengecekan'] ?? 'Oli mesin, rem, ban, radiator',
            ':jadwal' => $jadwal,
            ':terakhir' => $terakhir,
            ':status' => $input['status'] ?? 'Terjadwal',
            ':petugas' => $input['petugas'] ?? 'Tim Mekanik TripRent',
            ':catatan' => $input['catatan'] ?? '',
        ]);
        sendJsonResponse(true, 'Titik pemeliharaan mobil berhasil ditambahkan.', ['id' => (int)$conn->lastInsertId()]);
        break;

    case 'PUT':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $id = (int)($input['id'] ?? 0);
        if ($id <= 0) {
            sendJsonResponse(false, 'ID pemeliharaan diperlukan.', null, 400);
        }

        if (isset($input['status']) && !isset($input['titikLokasi'])) {
            $newStatus = $input['status'];
            $updateChecked = ($newStatus === 'Selesai') ? ", terakhir_dicek = CURRENT_TIMESTAMP" : "";
            $stmt = $conn->prepare("UPDATE car_maintenance SET status = :st $updateChecked WHERE id = :id");
            $stmt->execute([':st' => $newStatus, ':id' => $id]);
            sendJsonResponse(true, 'Status pengecekan diperbarui menjadi: ' . $newStatus);
        } else {
            $jadwal = isset($input['jadwalBerikutnya'])
                ? substr((string)$input['jadwalBerikutnya'], 0, 10)
                : date('Y-m-d');
            $stmt = $conn->prepare(
                "UPDATE car_maintenance SET car_id = :cid, car_name = :cname, titik_lokasi = :titik, rute_koridor = :rute, km_interval = :km, item_pengecekan = :items, jadwal_berikutnya = :jadwal, status = :status, petugas = :petugas, catatan = :catatan WHERE id = :id"
            );
            $stmt->execute([
                ':id' => $id,
                ':cid' => (int)($input['carId'] ?? 0),
                ':cname' => $input['carName'] ?? 'Armada TripRent',
                ':titik' => $input['titikLokasi'] ?? '',
                ':rute' => $input['ruteKoridor'] ?? '',
                ':km' => (int)($input['kmInterval'] ?? 5000),
                ':items' => $input['itemPengecekan'] ?? '',
                ':jadwal' => $jadwal,
                ':status' => $input['status'] ?? 'Terjadwal',
                ':petugas' => $input['petugas'] ?? 'Tim Mekanik TripRent',
                ':catatan' => $input['catatan'] ?? '',
            ]);
            sendJsonResponse(true, 'Data titik pemeliharaan berhasil diperbarui.');
        }
        break;

    case 'DELETE':
        requireRole(['admin']);
        $id = (int)($_GET['id'] ?? 0);
        if ($id <= 0) {
            sendJsonResponse(false, 'ID pemeliharaan diperlukan.', null, 400);
        }
        $stmt = $conn->prepare("DELETE FROM car_maintenance WHERE id = :id");
        $stmt->execute([':id' => $id]);
        sendJsonResponse(true, 'Titik pemeliharaan berhasil dihapus.');
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
