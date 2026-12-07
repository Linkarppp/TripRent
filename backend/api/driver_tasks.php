<?php
// backend/api/driver_tasks.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$authUser = requireRole(['driver', 'admin']);
$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

switch ($method) {
    case 'GET':
        $driverId = $_GET['driver_id'] ?? null;
        if (!$driverId && $authUser['role'] === 'driver') {
            $findDriver = $conn->prepare("SELECT id FROM drivers WHERE user_id = :uid LIMIT 1");
            $findDriver->execute([':uid' => $authUser['user_id']]);
            $dRow = $findDriver->fetch();
            $driverId = $dRow ? $dRow['id'] : null;
        }

        if ($driverId) {
            $stmt = $conn->prepare("SELECT b.* FROM bookings b WHERE b.driver_id = :did ORDER BY b.waktu DESC");
            $stmt->execute([':did' => $driverId]);
            $tasks = $stmt->fetchAll();
            sendJsonResponse(true, 'Daftar tugas perjalanan supir berhasil dimuat.', $tasks);
        } else {
            sendJsonResponse(true, 'Tidak ada tugas yang ditugaskan.', []);
        }
        break;

    case 'PUT':
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $orderCode = $input['kodeOrders'] ?? null;
        $taskStatus = $input['driverTaskStatus'] ?? null;

        if (!$orderCode || !$taskStatus) {
            sendJsonResponse(false, 'Kode pesanan dan status tugas diperlukan.', null, 400);
        }

        $stmt = $conn->prepare("UPDATE bookings SET driver_task_status = :ts WHERE kode_orders = :kode");
        $stmt->execute([':ts' => $taskStatus, ':kode' => $orderCode]);

        $drvQuery = $conn->prepare("SELECT driver_id FROM bookings WHERE kode_orders = :kode LIMIT 1");
        $drvQuery->execute([':kode' => $orderCode]);
        $drvRow = $drvQuery->fetch();
        $driverId = $drvRow ? $drvRow['driver_id'] : null;

        if ($taskStatus === 'Perjalanan Selesai') {
            $conn->prepare("UPDATE bookings SET status = 'Selesai' WHERE kode_orders = :kode")
                ->execute([':kode' => $orderCode]);
            if ($driverId) {
                $conn->prepare("UPDATE drivers SET total_perjalanan = total_perjalanan + 1, status_ketersediaan = 'Tersedia', tersedia = 1 WHERE id = :did")
                    ->execute([':did' => $driverId]);
            }
        } else if ($taskStatus === 'Dalam Perjalanan') {
            $conn->prepare("UPDATE bookings SET status = 'Proses' WHERE kode_orders = :kode")
                ->execute([':kode' => $orderCode]);
            if ($driverId) {
                $conn->prepare("UPDATE drivers SET status_ketersediaan = 'Dalam Perjalanan', tersedia = 0 WHERE id = :did")
                    ->execute([':did' => $driverId]);
            }
        }

        $conn->prepare(
            "UPDATE driver_assignments SET status_tugas = :ts WHERE order_id = (SELECT id FROM bookings WHERE kode_orders = :kode LIMIT 1)"
        )->execute([':ts' => $taskStatus, ':kode' => $orderCode]);

        sendJsonResponse(true, 'Status perjalanan berhasil diperbarui menjadi: ' . $taskStatus);
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
