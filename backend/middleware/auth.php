<?php
// backend/middleware/auth.php
require_once __DIR__ . '/../config/database.php';

function getRequestHeadersNormalized() {
    $normalized = [];
    if (function_exists('getallheaders')) {
        foreach (getallheaders() as $key => $val) {
            $normalized[strtolower($key)] = $val;
        }
    }
    if (!isset($normalized['x-role']) && isset($_SERVER['HTTP_X_ROLE'])) {
        $normalized['x-role'] = $_SERVER['HTTP_X_ROLE'];
    }
    if (!isset($normalized['x-user-id']) && isset($_SERVER['HTTP_X_USER_ID'])) {
        $normalized['x-user-id'] = $_SERVER['HTTP_X_USER_ID'];
    }
    if (!isset($normalized['authorization']) && isset($_SERVER['HTTP_AUTHORIZATION'])) {
        $normalized['authorization'] = $_SERVER['HTTP_AUTHORIZATION'];
    }
    return $normalized;
}

function getAuthUser() {
    $headers = getRequestHeadersNormalized();
    $role = isset($headers['x-role']) ? strtolower(trim($headers['x-role'])) : null;
    $userIdHeader = isset($headers['x-user-id']) ? trim($headers['x-user-id']) : null;
    $authHeader = isset($headers['authorization']) ? trim($headers['authorization']) : '';

    if (!empty($authHeader) && preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
        $token = trim($matches[1]);
        if (strpos($token, ':') !== false) {
            list($parsedRole, $parsedUserId) = explode(':', $token, 2);
            return [
                'role' => strtolower(trim($parsedRole)),
                'user_id' => trim($parsedUserId),
            ];
        }
    }

    if ($role) {
        return ['role' => $role, 'user_id' => $userIdHeader];
    }

    return null;
}

function requireRole($allowedRoles = []) {
    $user = getAuthUser();
    if (!$user) {
        sendJsonResponse(false, 'Autentikasi diperlukan. Silakan login.', null, 401);
    }

    if (!empty($allowedRoles)) {
        if (!in_array($user['role'], $allowedRoles)) {
            sendJsonResponse(
                false,
                'Akses Ditolak: Hak akses Anda (' . $user['role'] . ') tidak diizinkan membuka fitur ini.',
                null,
                403
            );
        }
    }

    return $user;
}
