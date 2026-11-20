import 'dart:convert';

class AppUser {
  final String username;
  final String password; // hashed
  final String namaLengkap;
  final String email;
  final String noTelp;
  final String foto;
  final String level;
  final String blokir;

  AppUser({
    required this.username,
    required this.password,
    required this.namaLengkap,
    required this.email,
    required this.noTelp,
    this.foto = '',
    this.level = 'user',
    this.blokir = 'N',
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'nama_lengkap': namaLengkap,
      'email': email,
      'no_telp': noTelp,
      'foto': foto,
      'level': level,
      'blokir': blokir,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      email: json['email'] ?? '',
      noTelp: json['no_telp'] ?? '',
      foto: json['foto'] ?? '',
      level: json['level'] ?? 'user',
      blokir: json['blokir'] ?? 'N',
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory AppUser.fromJsonString(String jsonString) {
    return AppUser.fromJson(jsonDecode(jsonString));
  }
}
