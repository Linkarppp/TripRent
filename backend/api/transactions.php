<?php
// backend/api/transactions.php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/auth.php';

$authUser = requireRole();
$method = $_SERVER['REQUEST_METHOD'];
$db = new Database();
$conn = $db->getConnection();

if (!$conn) {
    sendJsonResponse(false, 'Database MySQL belum terhubung.', null, 503);
}

function formatTransactionPayload($t) {
    return [
        'id' => $t['id'],
        'orderCode' => $t['order_code'],
        'customerName' => $t['customer_name'],
        'itemName' => $t['item_name'],
        'totalAmount' => (int)$t['total_amount'],
        'paymentMethod' => $t['payment_method'],
        'status' => $t['status'],
        'transactionDate' => date('c', strtotime($t['transaction_date'])),
        'proofImageUrl' => $t['proof_image_url'],
        'notes' => $t['notes'],
    ];
}

switch ($method) {
    case 'GET':
        if ($authUser['role'] === 'admin') {
            $stmt = $conn->query("SELECT t.* FROM transactions t ORDER BY t.transaction_date DESC");
        } else {
            $stmt = $conn->prepare("SELECT t.* FROM transactions t LEFT JOIN bookings b ON t.order_id = b.id WHERE b.user_id = :uid ORDER BY t.transaction_date DESC");
            $stmt->execute([':uid' => $authUser['user_id']]);
        }
        $transactions = array_map('formatTransactionPayload', $stmt->fetchAll());
        sendJsonResponse(true, 'Data transaksi berhasil diambil.', $transactions);
        break;

    case 'PUT':
        $input = json_decode(file_get_contents('php://input'), true) ?? [];
        $orderCode = $input['orderCode'] ?? null;
        if (!$orderCode) {
            sendJsonResponse(false, 'Kode pesanan diperlukan.', null, 400);
        }

        if (isset($input['status'])) {
            // Diizinkan oleh admin (verifikasi manual) atau pemilik pesanan (simulasi QRIS instan)
            $newStatus = $input['status']; // 'Lunas' | 'Ditolak' | 'Menunggu Verifikasi'
            $stmt = $conn->prepare("UPDATE transactions SET status = :st, verified_by = :vby, verified_at = CURRENT_TIMESTAMP WHERE order_code = :code");
            $stmt->execute([':st' => $newStatus, ':vby' => $authUser['user_id'], ':code' => $orderCode]);

            $bStmt = $conn->prepare("UPDATE bookings SET payment_status = :st WHERE kode_orders = :code");
            $bStmt->execute([':st' => $newStatus, ':code' => $orderCode]);

            sendJsonResponse(true, 'Pembayaran transaksi ' . $orderCode . ' diperbarui menjadi: ' . $newStatus);
        } else if (isset($input['proofImageUrl'])) {
            $proof = $input['proofImageUrl'];
            $stmt = $conn->prepare("UPDATE transactions SET proof_image_url = :proof, status = 'Menunggu Verifikasi' WHERE order_code = :code");
            $stmt->execute([':proof' => $proof, ':code' => $orderCode]);

            $bStmt = $conn->prepare("UPDATE bookings SET bukti_pembayaran = :proof, payment_status = 'Menunggu Verifikasi' WHERE kode_orders = :code");
            $bStmt->execute([':proof' => $proof, ':code' => $orderCode]);

            sendJsonResponse(true, 'Bukti pembayaran berhasil diunggah! Menunggu verifikasi admin.');
        } else {
            sendJsonResponse(false, 'Parameter transaksi tidak dikenali.', null, 400);
        }
        break;

    default:
        sendJsonResponse(false, 'Metode HTTP tidak didukung.', null, 405);
}
