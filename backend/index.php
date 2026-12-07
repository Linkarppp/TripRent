<?php
// backend/index.php
require_once __DIR__ . '/config/database.php';

$db = new Database();
$conn = $db->getConnection();

echo json_encode([
    'app' => 'TripRent REST API Backend',
    'version' => '1.1.0',
    'status' => 'online',
    'mysql_connected' => $conn !== null,
    'roles_supported' => ['admin', 'user', 'driver'],
    'endpoints' => [
        '/api/auth.php' => 'Login, register, update_photo',
        '/api/cars.php' => 'CRUD mobil & ketersediaan armada',
        '/api/drivers.php' => 'CRUD supir, toggle status & ketersediaan',
        '/api/users.php' => 'Kelola akun user pelanggan',
        '/api/maintenance.php' => 'Titik pemberhentian pengecekan mobil berkala',
        '/api/bookings.php' => 'Pemesanan tiket/mobil & penugasan supir',
        '/api/driver_tasks.php' => 'Daftar tugas perjalanan & status trip supir',
        '/api/transactions.php' => 'Verifikasi pembayaran transaksi',
        '/api/statistics.php' => 'Statistik ringkasan dashboard admin'
    ],
    'timestamp' => date('Y-m-d H:i:s')
]);
