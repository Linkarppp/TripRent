import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String username;
  final String password;
  final String namaLengkap;
  final String email;
  final String noTelp;
  final String foto;
  final String level;
  final String blokir;

  const AppUser({
    required this.username,
    required this.password,
    required this.namaLengkap,
    required this.email,
    required this.noTelp,
    this.foto = '',
    this.level = 'user',
    this.blokir = 'N',
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'namaLengkap': namaLengkap,
    'email': email,
    'noTelp': noTelp,
    'foto': foto,
    'level': level,
    'blokir': blokir,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    username: json['username'] as String? ?? '',
    password: json['password'] as String? ?? '',
    namaLengkap: json['namaLengkap'] as String? ?? '',
    email: json['email'] as String? ?? '',
    noTelp: json['noTelp'] as String? ?? '',
    foto: json['foto'] as String? ?? '',
    level: json['level'] as String? ?? 'user',
    blokir: json['blokir'] as String? ?? 'N',
  );
}

class AuthService {
  static const String _usersKey = 'triprent_users';
  static const String _currentUserKey = 'triprent_current_user';

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  /// Initialize the service and seed default user if no users exist.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null || usersJson.isEmpty) {
      // Pre-seed with default demo users matching the SQL users table
      final defaultUsers = [
        AppUser(
          username: 'admin',
          password: _hashPassword('admin123'),
          namaLengkap: 'Administrator TripRent',
          email: 'admin@triprent.com',
          noTelp: '0812-6777-1344',
          foto: '',
          level: 'admin',
          blokir: 'N',
        ),
        AppUser(
          username: 'robby',
          password: _hashPassword('robby123'),
          namaLengkap: 'Robby Prihandaya',
          email: 'robby.prihandaya@gmail.com',
          noTelp: '0812-6777-1344',
          foto: '',
          level: 'user',
          blokir: 'N',
        ),
      ];
      await prefs.setString(_usersKey, jsonEncode(defaultUsers.map((u) => u.toJson()).toList()));
    }
  }

  /// Simple hash function for passwords (base64 encode for demo purposes).
  static String _hashPassword(String password) {
    return base64Encode(utf8.encode(password));
  }

  /// Get all registered users from SharedPreferences.
  Future<List<AppUser>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null || usersJson.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(usersJson);
    return decoded.map((e) => AppUser.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Save users list to SharedPreferences.
  Future<void> _saveUsers(List<AppUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  /// Register a new user.
  /// Returns null on success, or an error message string on failure.
  Future<String?> register({
    required String username,
    required String password,
    required String namaLengkap,
    required String email,
    required String noTelp,
  }) async {
    // Validate fields
    if (username.trim().isEmpty) return 'Username tidak boleh kosong';
    if (password.trim().isEmpty) return 'Password tidak boleh kosong';
    if (password.trim().length < 6) return 'Password minimal 6 karakter';
    if (namaLengkap.trim().isEmpty) return 'Nama lengkap tidak boleh kosong';
    if (email.trim().isEmpty) return 'Email tidak boleh kosong';
    if (!_isValidEmail(email.trim())) return 'Format email tidak valid';
    if (noTelp.trim().isEmpty) return 'Nomor telepon tidak boleh kosong';

    final users = await _getUsers();

    // Check duplicate username
    if (users.any((u) => u.username.toLowerCase() == username.trim().toLowerCase())) {
      return 'Username sudah terdaftar';
    }

    // Check duplicate email
    if (users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      return 'Email sudah terdaftar';
    }

    final newUser = AppUser(
      username: username.trim(),
      password: _hashPassword(password.trim()),
      namaLengkap: namaLengkap.trim(),
      email: email.trim(),
      noTelp: noTelp.trim(),
      foto: '',
      level: 'user',
      blokir: 'N',
    );

    users.add(newUser);
    await _saveUsers(users);
    return null; // success
  }

  /// Login with username and password.
  /// Returns null on success, or an error message string on failure.
  Future<String?> login(String username, String password) async {
    if (username.trim().isEmpty) return 'Username tidak boleh kosong';
    if (password.trim().isEmpty) return 'Password tidak boleh kosong';

    final users = await _getUsers();
    final hashedPassword = _hashPassword(password.trim());

    final matchIndex = users.indexWhere(
      (u) => u.username.toLowerCase() == username.trim().toLowerCase() && u.password == hashedPassword,
    );

    if (matchIndex == -1) {
      return 'Username atau password salah';
    }

    final user = users[matchIndex];

    if (user.blokir == 'Y') {
      return 'Akun Anda telah diblokir. Hubungi admin.';
    }

    // Save current user session
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    return null; // success
  }

  /// Logout the current user.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  /// Get the currently logged-in user, or null if not logged in.
  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);
    if (userJson == null || userJson.isEmpty) return null;
    return AppUser.fromJson(jsonDecode(userJson));
  }

  /// Check if a user is currently logged in.
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  /// Validate email format.
  static bool _isValidEmail(String email) {
    return RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(email);
  }
}
