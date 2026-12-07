<?php
// backend/api/cars.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatCarPayload($c) {
    return [
        'id' => (int)$c['id'],
        'nama' => $c['nama'],
        'namaSeo' => $c['nama_seo'],
        'hargaSewa' => (int)$c['harga_sewa'],
        'hargaSopir' => (int)$c['harga_sopir'],
        'durasi' => (int)$c['durasi'],
        'termasuk' => $c['termasuk'],
        'mesin' => $c['mesin'],
        'tahun' => $c['tahun'],
        'kapasitas' => $c['kapasitas'],
        'stok' => (int)$c['stok'],
        'keterangan' => $c['keterangan'],
        'gambarUtama' => $c['gambar_utama'],
        'category' => $c['category'],
        'transmisi' => $c['transmisi'],
        'rating' => (float)$c['rating'],
        'aktif' => (int)$c['aktif'] === 1,
        'hits' => (int)$c['hits'],
    ];
}

switch ($method) {
    case 'GET':
        $stmt = $conn->query("SELECT * FROM cars ORDER BY id ASC");
        $rows = $stmt->fetchAll();
        $cars = array_map('formatCarPayload', $rows);
        sendJsonResponse(true, 'Data armada mobil berhasil dimuat.', $cars);
        break;

    case 'POST':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $nama = trim($input['nama'] ?? '');
        if ($nama === '') {
            sendJsonResponse(false, 'Nama mobil wajib diisi.', null, 400);
        }
        $stmt = $conn->prepare(
            "INSERT INTO cars (nama, nama_seo, harga_sewa, harga_sopir, durasi, termasuk, mesin, tahun, kapasitas, stok, keterangan, gambar_utama, category, transmisi, rating, aktif, hits)
             VALUES (:nama, :seo, :harga_sewa, :harga_sopir, :durasi, :termasuk, :mesin, :tahun, :kapasitas, :stok, :keterangan, :gambar, :category, :transmisi, :rating, 1, 0)"
        );
        $stmt->execute([
            ':nama' => $nama,
            ':seo' => $input['namaSeo'] ?? strtolower(preg_replace('/[^a-z0-9]+/', '-', strtolower($nama))),
            ':harga_sewa' => (int)($input['hargaSewa'] ?? 350000),
            ':harga_sopir' => (int)($input['hargaSopir'] ?? 200000),
            ':durasi' => (int)($input['durasi'] ?? 1),
            ':termasuk' => $input['termasuk'] ?? 'Mobil Saja',
            ':mesin' => $input['mesin'] ?? '1500 cc',
            ':tahun' => $input['tahun'] ?? '2023',
            ':kapasitas' => $input['kapasitas'] ?? '7 Orang',
            ':stok' => (int)($input['stok'] ?? 1),
            ':keterangan' => $input['keterangan'] ?? '',
            ':gambar' => $input['gambarUtama'] ?? '',
            ':category' => $input['category'] ?? 'Mobil Keluarga (7 Kursi)',
            ':transmisi' => $input['transmisi'] ?? 'Otomatis',
            ':rating' => (float)($input['rating'] ?? 4.8),
        ]);
        sendJsonResponse(true, 'Mobil baru berhasil ditambahkan.', ['id' => (int)$conn->lastInsertId()]);
        break;

    case 'PUT':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $id = $input['id'] ?? null;
        if (!$id) {
            sendJsonResponse(false, 'ID mobil tidak ditemukan.', null, 400);
        }

        if (!empty($input['toggleAktif'])) {
            $stmt = $conn->prepare("UPDATE cars SET aktif = NOT aktif WHERE id = :id");
            $stmt->execute([':id' => $id]);
        } else {
            $stmt = $conn->prepare(
                "UPDATE cars SET nama = :nama, harga_sewa = :harga_sewa, harga_sopir = :harga_sopir, termasuk = :termasuk, mesin = :mesin, tahun = :tahun, kapasitas = :kapasitas, stok = :stok, keterangan = :keterangan, gambar_utama = :gambar, category = :category, transmisi = :transmisi, aktif = :aktif WHERE id = :id"
            );
            $stmt->execute([
                ':id' => $id,
                ':nama' => $input['nama'],
                ':harga_sewa' => (int)$input['hargaSewa'],
                ':harga_sopir' => (int)($input['hargaSopir'] ?? 200000),
                ':termasuk' => $input['termasuk'] ?? 'Mobil Saja',
                ':mesin' => $input['mesin'] ?? '1500 cc',
                ':tahun' => $input['tahun'] ?? '2023',
                ':kapasitas' => $input['kapasitas'] ?? '7 Orang',
                ':stok' => (int)$input['stok'],
                ':keterangan' => $input['keterangan'] ?? '',
                ':gambar' => $input['gambarUtama'] ?? '',
                ':category' => $input['category'] ?? 'Mobil Keluarga (7 Kursi)',
                ':transmisi' => $input['transmisi'] ?? 'Otomatis',
                ':aktif' => (!isset($input['aktif']) || $input['aktif']) ? 1 : 0,
            ]);
        }
        sendJsonResponse(true, 'Data mobil berhasil diperbarui.');
        break;

    case 'DELETE':
        requireRole(['admin']);
        $id = $_GET['id'] ?? null;
        if (!$id) {
            sendJsonResponse(false, 'ID mobil diperlukan.', null, 400);
        }
        $stmt = $conn->prepare("DELETE FROM cars WHERE id = :id");
        $stmt->execute([':id' => $id]);
        sendJsonResponse(true, 'Mobil berhasil dihapus.');
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
