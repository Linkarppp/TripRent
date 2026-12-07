import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/car.dart';
import '../models/car_maintenance.dart';
import '../models/driver.dart';
import '../models/order.dart';
import '../models/transaction.dart';
import '../models/user.dart';

typedef ApiResponse = ({
  bool reachable,
  bool success,
  String message,
  dynamic data,
});

class ApiService {
  static final ApiService instance = ApiService._internal();
  ApiService._internal();
  factory ApiService() => instance;

  static const String _envApiUrl = String.fromEnvironment(
    'TRIPRENT_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  // Base URL backend REST API (PHP + MySQL XAMPP)
  String baseUrl = _envApiUrl;
  Duration requestTimeout = const Duration(seconds: 3);

  String? _authToken;
  String? _sessionRole;
  String? _sessionUserId;
  bool isBackendConnected = false;

  void setSession({String? token, String? role, String? userId}) {
    _authToken = token;
    _sessionRole = role;
    _sessionUserId = userId;
  }

  void clearSession() {
    _authToken = null;
    _sessionRole = null;
    _sessionUserId = null;
  }

  Map<String, String> _buildHeaders({String? roleOverride, String? userIdOverride}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    final role = roleOverride ?? _sessionRole ?? 'user';
    headers['X-Role'] = role;
    final uid = userIdOverride ?? _sessionUserId;
    if (uid != null && uid.isNotEmpty) {
      headers['X-User-Id'] = uid;
    }
    return headers;
  }

  Future<ApiResponse> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? roleOverride,
    String? userIdOverride,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path');
      final headers = _buildHeaders(
        roleOverride: roleOverride,
        userIdOverride: userIdOverride,
      );

      late http.Response response;
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(requestTimeout);
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(requestTimeout);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(requestTimeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(requestTimeout);
          break;
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return (
          reachable: false,
          success: false,
          message: 'Format respons server tidak valid.',
          data: null,
        );
      }

      // 503 berarti PHP berjalan tetapi MySQL belum nyala -> anggap backend belum siap
      if (response.statusCode == 503) {
        isBackendConnected = false;
        return (
          reachable: false,
          success: false,
          message: decoded['message']?.toString() ?? 'Database MySQL belum aktif.',
          data: null,
        );
      }

      isBackendConnected = true;
      final ok = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['status'] == true;
      return (
        reachable: true,
        success: ok,
        message: decoded['message']?.toString() ?? '',
        data: decoded['data'],
      );
    } catch (_) {
      isBackendConnected = false;
      return (
        reachable: false,
        success: false,
        message: 'Server backend tidak terjangkau.',
        data: null,
      );
    }
  }

  // --- 1. Autentikasi & Profil ---
  Future<({bool reachable, bool success, String message, User? user})> login({
    required String identifier,
    required String password,
  }) async {
    final res = await _send(
      'POST',
      '/api/auth.php',
      body: {'identifier': identifier, 'password': password},
    );
    if (!res.reachable) {
      return (reachable: false, success: false, message: res.message, user: null);
    }
    if (!res.success || res.data is! Map) {
      return (reachable: true, success: false, message: res.message, user: null);
    }
    final data = Map<String, dynamic>.from(res.data as Map);
    final userMap = Map<String, dynamic>.from(data['user'] as Map);
    final user = User.fromJson(userMap);
    final token = data['token']?.toString() ?? '${user.role}:${user.id}';
    setSession(token: token, role: user.role, userId: user.id);
    return (reachable: true, success: true, message: res.message, user: user);
  }

  Future<({bool reachable, bool success, String message, User? user})> register({
    required String namaLengkap,
    required String email,
    required String noTelp,
    required String password,
    String? username,
    String? noSim,
    String role = 'user',
  }) async {
    final res = await _send(
      'POST',
      '/api/auth.php?action=register',
      body: {
        'namaLengkap': namaLengkap,
        'email': email,
        'noTelp': noTelp,
        'password': password,
        'username': ?username,
        'noSim': ?noSim,
        'role': role,
      },
      roleOverride: role,
    );
    if (!res.reachable) {
      return (reachable: false, success: false, message: res.message, user: null);
    }
    if (!res.success || res.data is! Map) {
      return (reachable: true, success: false, message: res.message, user: null);
    }
    final data = Map<String, dynamic>.from(res.data as Map);
    final user = data['user'] is Map
        ? User.fromJson(Map<String, dynamic>.from(data['user'] as Map))
        : null;
    return (reachable: true, success: true, message: res.message, user: user);
  }

  Future<bool> updateCurrentUserPhoto(String userId, String? fotoUrl) async {
    final res = await _send(
      'POST',
      '/api/auth.php?action=update_photo',
      body: {'userId': userId, 'foto': fotoUrl},
    );
    return res.reachable && res.success;
  }

  // --- 2. Fetch Data (Sinkronisasi dari MySQL) ---
  Future<List<Car>?> fetchCars() async {
    final res = await _send('GET', '/api/cars.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => Car.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<Driver>?> fetchDrivers() async {
    final res = await _send('GET', '/api/drivers.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => Driver.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<User>?> fetchUsers() async {
    final res = await _send('GET', '/api/users.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => User.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<RentalOrder>?> fetchOrders({
    required List<Car> cars,
    required List<Driver> drivers,
  }) async {
    final res = await _send('GET', '/api/bookings.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => RentalOrder.fromJson(
              Map<String, dynamic>.from(e as Map),
              cars: cars,
              drivers: drivers,
            ))
        .toList();
  }

  Future<List<TransactionRecord>?> fetchTransactions() async {
    final res = await _send('GET', '/api/transactions.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => TransactionRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // --- 3. Kelola User ---
  Future<bool> addUser(User user) async {
    final res = await _send('POST', '/api/users.php', body: user.toJson());
    return res.reachable && res.success;
  }

  Future<bool> updateUser(User user) async {
    final res = await _send('PUT', '/api/users.php', body: user.toJson());
    return res.reachable && res.success;
  }

  Future<bool> toggleUserStatus(String userId) async {
    final res = await _send(
      'PUT',
      '/api/users.php',
      body: {'id': userId, 'toggleStatus': true},
    );
    return res.reachable && res.success;
  }

  Future<bool> deleteUser(String userId) async {
    final res = await _send('DELETE', '/api/users.php?id=${Uri.encodeComponent(userId)}');
    return res.reachable && res.success;
  }

  // --- 4. Kelola Mobil ---
  Future<int?> addCar(Car car) async {
    final res = await _send('POST', '/api/cars.php', body: car.toJson());
    if (res.reachable && res.success && res.data is Map) {
      return int.tryParse((res.data as Map)['id']?.toString() ?? '');
    }
    return null;
  }

  Future<bool> updateCar(Car car) async {
    final res = await _send('PUT', '/api/cars.php', body: car.toJson());
    return res.reachable && res.success;
  }

  Future<bool> deleteCar(int carId) async {
    final res = await _send('DELETE', '/api/cars.php?id=$carId');
    return res.reachable && res.success;
  }

  Future<bool> toggleCarAvailability(int carId) async {
    final res = await _send(
      'PUT',
      '/api/cars.php',
      body: {'id': carId, 'toggleAktif': true},
    );
    return res.reachable && res.success;
  }

  // --- 5. Kelola Supir ---
  Future<int?> addDriver(
    Driver driver, {
    String? username,
    String? password,
  }) async {
    final payload = Map<String, dynamic>.from(driver.toJson())
      ..['username'] = username
      ..['password'] = password;
    final res = await _send('POST', '/api/drivers.php', body: payload);
    if (res.reachable && res.success && res.data is Map) {
      return int.tryParse((res.data as Map)['driverId']?.toString() ?? '');
    }
    return null;
  }

  Future<bool> updateDriver(Driver driver) async {
    final res = await _send('PUT', '/api/drivers.php', body: driver.toJson());
    return res.reachable && res.success;
  }

  Future<bool> deleteDriver(int driverId) async {
    final res = await _send('DELETE', '/api/drivers.php?id=$driverId');
    return res.reachable && res.success;
  }

  Future<bool> updateDriverAvailability(int driverId, String status) async {
    final res = await _send(
      'PUT',
      '/api/drivers.php',
      body: {'id': driverId, 'statusKetersediaan': status},
    );
    return res.reachable && res.success;
  }

  Future<bool> toggleDriverStatus(int driverId) async {
    final res = await _send(
      'PUT',
      '/api/drivers.php',
      body: {'id': driverId, 'toggleAktif': true},
    );
    return res.reachable && res.success;
  }

  // --- 6. Pemesanan & Penugasan Supir ---
  Future<bool> createOrder(RentalOrder order) async {
    final res = await _send('POST', '/api/bookings.php', body: order.toJson());
    return res.reachable && res.success;
  }

  Future<bool> updateOrderStatus(String orderCode, String status) async {
    final res = await _send(
      'PUT',
      '/api/bookings.php',
      body: {'kodeOrders': orderCode, 'status': status},
    );
    return res.reachable && res.success;
  }

  Future<bool> assignDriver(String orderCode, int driverId) async {
    final res = await _send(
      'PUT',
      '/api/bookings.php',
      body: {'kodeOrders': orderCode, 'assignDriverId': driverId},
    );
    return res.reachable && res.success;
  }

  Future<bool> deleteOrder(String orderCode) async {
    final res = await _send(
      'DELETE',
      '/api/bookings.php?kodeOrders=${Uri.encodeComponent(orderCode)}',
    );
    return res.reachable && res.success;
  }

  Future<bool> updateDriverTaskStatus(String orderCode, String newStatus) async {
    final res = await _send(
      'PUT',
      '/api/driver_tasks.php',
      body: {'kodeOrders': orderCode, 'driverTaskStatus': newStatus},
    );
    return res.reachable && res.success;
  }

  // --- 7. Transaksi ---
  Future<bool> verifyPayment(String orderCode, String status) async {
    final res = await _send(
      'PUT',
      '/api/transactions.php',
      body: {'orderCode': orderCode, 'status': status},
    );
    return res.reachable && res.success;
  }

  Future<bool> uploadPaymentProof(String orderCode, String proofUrl) async {
    final res = await _send(
      'PUT',
      '/api/transactions.php',
      body: {'orderCode': orderCode, 'proofImageUrl': proofUrl},
    );
    return res.reachable && res.success;
  }

  // --- 8. Pemeliharaan Mobil Berkala ---
  Future<List<CarMaintenance>?> fetchMaintenanceCheckpoints() async {
    final res = await _send('GET', '/api/maintenance.php');
    if (!res.reachable || !res.success || res.data is! List) return null;
    return (res.data as List)
        .map((e) => CarMaintenance.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<int?> addMaintenanceCheckpoint(CarMaintenance item) async {
    final res = await _send('POST', '/api/maintenance.php', body: item.toJson());
    if (res.reachable && res.success && res.data is Map) {
      return int.tryParse((res.data as Map)['id']?.toString() ?? '');
    }
    return null;
  }

  Future<bool> updateMaintenanceCheckpoint(CarMaintenance item) async {
    final res = await _send('PUT', '/api/maintenance.php', body: item.toJson());
    return res.reachable && res.success;
  }

  Future<bool> updateMaintenanceStatus(int id, String status) async {
    final res = await _send(
      'PUT',
      '/api/maintenance.php',
      body: {'id': id, 'status': status},
    );
    return res.reachable && res.success;
  }

  Future<bool> deleteMaintenanceCheckpoint(int id) async {
    final res = await _send('DELETE', '/api/maintenance.php?id=$id');
    return res.reachable && res.success;
  }
}
