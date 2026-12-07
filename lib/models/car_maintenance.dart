class CarMaintenance {
  final int id;
  final int carId;
  final String carName;
  final String titikLokasi;
  final String ruteKoridor;
  final int kmInterval;
  final String itemPengecekan;
  final DateTime jadwalBerikutnya;
  final DateTime? terakhirDicek;
  final String status; // 'Terjadwal' | 'Perlu Cek' | 'Sedang Dicek' | 'Selesai'
  final String petugas;
  final String catatan;

  const CarMaintenance({
    required this.id,
    required this.carId,
    required this.carName,
    required this.titikLokasi,
    required this.ruteKoridor,
    required this.kmInterval,
    required this.itemPengecekan,
    required this.jadwalBerikutnya,
    this.terakhirDicek,
    this.status = 'Terjadwal',
    this.petugas = 'Tim Mekanik TripRent',
    this.catatan = '',
  });

  CarMaintenance copyWith({
    int? id,
    int? carId,
    String? carName,
    String? titikLokasi,
    String? ruteKoridor,
    int? kmInterval,
    String? itemPengecekan,
    DateTime? jadwalBerikutnya,
    DateTime? terakhirDicek,
    bool clearTerakhirDicek = false,
    String? status,
    String? petugas,
    String? catatan,
  }) {
    return CarMaintenance(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      carName: carName ?? this.carName,
      titikLokasi: titikLokasi ?? this.titikLokasi,
      ruteKoridor: ruteKoridor ?? this.ruteKoridor,
      kmInterval: kmInterval ?? this.kmInterval,
      itemPengecekan: itemPengecekan ?? this.itemPengecekan,
      jadwalBerikutnya: jadwalBerikutnya ?? this.jadwalBerikutnya,
      terakhirDicek: clearTerakhirDicek ? null : (terakhirDicek ?? this.terakhirDicek),
      status: status ?? this.status,
      petugas: petugas ?? this.petugas,
      catatan: catatan ?? this.catatan,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'carId': carId,
      'carName': carName,
      'titikLokasi': titikLokasi,
      'ruteKoridor': ruteKoridor,
      'kmInterval': kmInterval,
      'itemPengecekan': itemPengecekan,
      'jadwalBerikutnya': jadwalBerikutnya.toIso8601String(),
      'terakhirDicek': terakhirDicek?.toIso8601String(),
      'status': status,
      'petugas': petugas,
      'catatan': catatan,
    };
  }

  factory CarMaintenance.fromJson(Map<String, dynamic> json) {
    return CarMaintenance(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      carId: json['carId'] is int
          ? json['carId'] as int
          : int.tryParse((json['carId'] ?? json['car_id'] ?? '0').toString()) ?? 0,
      carName: (json['carName'] ?? json['car_name'] ?? '').toString(),
      titikLokasi: (json['titikLokasi'] ?? json['titik_lokasi'] ?? '').toString(),
      ruteKoridor: (json['ruteKoridor'] ?? json['rute_koridor'] ?? '').toString(),
      kmInterval: json['kmInterval'] is int
          ? json['kmInterval'] as int
          : int.tryParse((json['kmInterval'] ?? json['km_interval'] ?? '5000').toString()) ?? 5000,
      itemPengecekan: (json['itemPengecekan'] ?? json['item_pengecekan'] ?? '').toString(),
      jadwalBerikutnya: DateTime.tryParse(
            (json['jadwalBerikutnya'] ?? json['jadwal_berikutnya'] ?? '').toString(),
          ) ??
          DateTime.now(),
      terakhirDicek: (json['terakhirDicek'] ?? json['terakhir_dicek']) != null
          ? DateTime.tryParse(
              (json['terakhirDicek'] ?? json['terakhir_dicek']).toString(),
            )
          : null,
      status: (json['status'] ?? 'Terjadwal').toString(),
      petugas: (json['petugas'] ?? 'Tim Mekanik TripRent').toString(),
      catatan: (json['catatan'] ?? '').toString(),
    );
  }
}
