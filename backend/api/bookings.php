<?php
// backend/api/bookings.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$authUser = requireRole(); // Membutuhkan login (Admin, User, atau Driver)
$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatBookingPayload($b) {
    return [
        'id' => (int)$b['id'],
        'kodeOrders' => $b['kode_orders'],
        'userId' => $b['user_id'] ?? 'guest',
        'namaPemesan' => $b['nama_pemesan'],
        'email' => $b['email'],
        'noTelpon' => $b['no_telpon'],
        'keterangan' => $b['keterangan'] ?? '',
        'jemput' => $b['jemput'],
        'tujuan' => $b['tujuan'],
        'status' => $b['status'],
        'waktu' => date('c', strtotime($b['waktu'])),
        'carId' => $b['car_id'] !== null ? (int)$b['car_id'] : null,
        'driverId' => $b['driver_id'] !== null ? (int)$b['driver_id'] : null,
        'pakaiSopir' => (int)$b['pakai_sopir'] === 1,
        'dariTanggal' => $b['dari_tanggal'],
        'sampaiTanggal' => $b['sampai_tanggal'],
        'sewaPerhari' => (int)$b['sewa_perhari'],
        'totalHari' => (int)$b['total_hari'],
        'totalHarga' => (int)$b['total_harga'],
        'bankPembayaran' => $b['bank_pembayaran'],
        'isTicket' => (int)$b['is_ticket'] === 1,
        'ticketTitle' => $b['ticket_title'],
        'driverTaskStatus' => $b['driver_task_status'],
        'paymentStatus' => $b['payment_status'],
        'buktiPembayaran' => $b['bukti_pembayaran'],
        'passengerCount' => (int)($b['passenger_count'] ?? 1),
        'seatNumbers' => $b['seat_numbers'],
        'paymentMethodType' => $b['payment_method_type'] ?? 'Transfer Bank',
        'departureTime' => $b['departure_time'],
        'distanceKm' => (int)($b['distance_km'] ?? 0),
        'driverFee' => (int)($b['driver_fee'] ?? 0),
        'fuelCost' => (int)($b['fuel_cost'] ?? 0),
    ];
}

switch ($method) {
    case 'GET':
        if ($authUser['role'] === 'admin') {
            $stmt = $conn->query("SELECT * FROM bookings ORDER BY waktu DESC, id DESC");
            $rows = $stmt->fetchAll();
        } else if ($authUser['role'] === 'driver') {
            $dStmt = $conn->prepare("SELECT id FROM drivers WHERE user_id = :uid LIMIT 1");
            $dStmt->execute([':uid' => $authUser['user_id']]);
            $driverRow = $dStmt->fetch();
            $did = $driverRow ? (int)$driverRow['id'] : (isset($_GET['driver_id']) ? (int)$_GET['driver_id'] : 0);

            $stmt = $conn->prepare("SELECT * FROM bookings WHERE driver_id = :did ORDER BY waktu DESC, id DESC");
            $stmt->execute([':did' => $did]);
            $rows = $stmt->fetchAll();
        } else {
            $stmt = $conn->prepare("SELECT * FROM bookings WHERE user_id = :uid ORDER BY waktu DESC, id DESC");
            $stmt->execute([':uid' => $authUser['user_id']]);
            $rows = $stmt->fetchAll();
        }
        $bookings = array_map('formatBookingPayload', $rows);
        sendJsonResponse(true, 'Data pemesanan berhasil diambil.', $bookings);
        break;

    case 'POST':
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $orderCode = !empty($input['kodeOrders']) ? $input['kodeOrders'] : ('TRX-' . date('YmdHis'));
        $dari = isset($input['dariTanggal']) ? substr((string)$input['dariTanggal'], 0, 10) : date('Y-m-d');
        $sampai = isset($input['sampaiTanggal']) ? substr((string)$input['sampaiTanggal'], 0, 10) : date('Y-m-d');
        $userId = !empty($input['userId']) ? $input['userId'] : $authUser['user_id'];
        $carId = $input['carId'] ?? null;
        $driverId = $input['driverId'] ?? null;
        $isTicket = !empty($input['isTicket']) ? 1 : 0;
        $ticketTitle = $input['ticketTitle'] ?? null;
        $paymentStatus = $input['paymentStatus'] ?? 'Menunggu Verifikasi';
        $bank = $input['bankPembayaran'] ?? 'Transfer Bank (BCA)';

        $stmt = $conn->prepare(
            "INSERT INTO bookings (
                kode_orders, user_id, nama_pemesan, email, no_telpon, keterangan,
                jemput, tujuan, status, car_id, driver_id, pakai_sopir,
                dari_tanggal, sampai_tanggal, sewa_perhari, total_hari, total_harga,
                bank_pembayaran, is_ticket, ticket_title, driver_task_status, payment_status,
                bukti_pembayaran, passenger_count, seat_numbers, payment_method_type,
                departure_time, distance_km, driver_fee, fuel_cost
             ) VALUES (
                :kode, :uid, :nama, :email, :telp, :ket,
                :jemput, :tujuan, :status, :carId, :driverId, :pakaiSopir,
                :dari, :sampai, :perhari, :hari, :total,
                :bank, :isTicket, :ticketTitle, :taskStatus, :payStatus,
                :bukti, :passengers, :seats, :payType,
                :depTime, :distKm, :driverFee, :fuelCost
             )"
        );
        $stmt->execute([
            ':kode' => $orderCode,
            ':uid' => $userId,
            ':nama' => $input['namaPemesan'] ?? '',
            ':email' => $input['email'] ?? '',
            ':telp' => $input['noTelpon'] ?? '',
            ':ket' => $input['keterangan'] ?? '',
            ':jemput' => $input['jemput'] ?? '',
            ':tujuan' => $input['tujuan'] ?? '',
            ':status' => $input['status'] ?? 'Pending',
            ':carId' => $carId,
            ':driverId' => $driverId,
            ':pakaiSopir' => !empty($input['pakaiSopir']) ? 1 : 0,
            ':dari' => $dari,
            ':sampai' => $sampai,
            ':perhari' => (int)($input['sewaPerhari'] ?? 0),
            ':hari' => (int)($input['totalHari'] ?? 1),
            ':total' => (int)($input['totalHarga'] ?? 0),
            ':bank' => $bank,
            ':isTicket' => $isTicket,
            ':ticketTitle' => $ticketTitle,
            ':taskStatus' => $input['driverTaskStatus'] ?? 'Menunggu Konfirmasi',
            ':payStatus' => $paymentStatus,
            ':bukti' => $input['buktiPembayaran'] ?? null,
            ':passengers' => (int)($input['passengerCount'] ?? 1),
            ':seats' => $input['seatNumbers'] ?? null,
            ':payType' => $input['paymentMethodType'] ?? 'Transfer Bank',
            ':depTime' => $input['departureTime'] ?? null,
            ':distKm' => (int)($input['distanceKm'] ?? 0),
            ':driverFee' => (int)($input['driverFee'] ?? 0),
            ':fuelCost' => (int)($input['fuelCost'] ?? 0),
        ]);

        $orderId = (int)$conn->lastInsertId();

        $itemName = $ticketTitle;
        if (!$itemName && $carId) {
            $cStmt = $conn->prepare("SELECT nama FROM cars WHERE id = :cid LIMIT 1");
            $cStmt->execute([':cid' => $carId]);
            $cRow = $cStmt->fetch();
            $itemName = $cRow ? $cRow['nama'] : 'Mobil Rental';
        }
        if (!$itemName) {
            $itemName = $isTicket ? 'Tiket Travel' : 'Mobil Rental';
        }

        $trans = $conn->prepare(
            "INSERT INTO transactions (id, order_id, order_code, customer_name, item_name, total_amount, payment_method, status, proof_image_url)
             VALUES (:id, :oid, :code, :cname, :item, :amount, :method, :status, :proof)"
        );
        $trans->execute([
            ':id' => 'TXN-' . $orderId,
            ':oid' => $orderId,
            ':code' => $orderCode,
            ':cname' => $input['namaPemesan'] ?? '',
            ':item' => $itemName,
            ':amount' => (int)($input['totalHarga'] ?? 0),
            ':method' => $bank,
            ':status' => $paymentStatus,
            ':proof' => $input['buktiPembayaran'] ?? null,
        ]);

        sendJsonResponse(true, 'Pemesanan berhasil dibuat!', [
            'kodeOrders' => $orderCode,
            'id' => $orderId,
        ]);
        break;

    case 'PUT':
        requireRole(['admin']);
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $orderCode = $input['kodeOrders'] ?? null;
        if (!$orderCode) {
            sendJsonResponse(false, 'Kode pesanan diperlukan.', null, 400);
        }

        if (isset($input['assignDriverId'])) {
            $driverId = (int)$input['assignDriverId'];
            $stmt = $conn->prepare(
                "UPDATE bookings SET driver_id = :did, pakai_sopir = 1, driver_task_status = 'Menunggu Konfirmasi' WHERE kode_orders = :kode"
            );
            $stmt->execute([':did' => $driverId, ':kode' => $orderCode]);

            $assignStmt = $conn->prepare(
                "INSERT INTO driver_assignments (order_id, driver_id, assigned_by, status_tugas, catatan)
                 SELECT id, :did, 'admin', 'Menunggu Konfirmasi', 'Ditugaskan oleh Admin' FROM bookings WHERE kode_orders = :kode LIMIT 1"
            );
            $assignStmt->execute([':did' => $driverId, ':kode' => $orderCode]);

            sendJsonResponse(true, 'Supir berhasil ditugaskan ke pesanan ' . $orderCode);
        } else if (isset($input['status'])) {
            $newStatus = $input['status'];
            $stmt = $conn->prepare("UPDATE bookings SET status = :st WHERE kode_orders = :kode");
            $stmt->execute([':st' => $newStatus, ':kode' => $orderCode]);
            sendJsonResponse(true, 'Status pesanan berhasil diubah menjadi: ' . $newStatus);
        } else {
            sendJsonResponse(false, 'Parameter pembaruan tidak dikenali.', null, 400);
        }
        break;

    case 'DELETE':
        requireRole(['admin']);
        $code = $_GET['kodeOrders'] ?? null;
        if (!$code) {
            sendJsonResponse(false, 'Kode pesanan diperlukan.', null, 400);
        }
        $stmt = $conn->prepare("DELETE FROM bookings WHERE kode_orders = :kode");
        $stmt->execute([':kode' => $code]);
        sendJsonResponse(true, 'Pesanan berhasil dihapus.');
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
