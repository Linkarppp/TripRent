import 'car.dart';
import 'driver.dart';

class RentalOrder {
  final int id;
  final String kodeOrders;
  final String namaPemesan;
  final String email;
  final String noTelpon;
  final String keterangan;
  final String jemput;
  final String tujuan;
  final String status; // 'Pending' | 'Proses' | 'Selesai' | 'Dibatalkan'
  final DateTime waktu;
  final Car car;
  final Driver? driver;
  final bool pakaiSopir;
  final DateTime dariTanggal;
  final DateTime sampaiTanggal;
  final int sewaPerhari;
  final int totalHari;
  final int totalHarga;
  final String bankPembayaran;
  final bool isTicket;
  final String? ticketTitle;
  final String userId; // ID akun user pemesan
  final int? driverId; // ID driver yang ditugaskan
  final String driverTaskStatus; // 'Menunggu Konfirmasi' | 'Diterima' | 'Dalam Perjalanan' | 'Perjalanan Selesai' | 'Ditolak'
  final String paymentStatus; // 'Menunggu Verifikasi' | 'Lunas' | 'Ditolak'
  final String? buktiPembayaran;
  final int passengerCount;
  final String? seatNumbers;
  final String? paymentMethodType;
  final String? departureTime;
  final int distanceKm; // Estimasi / jarak tempuh perjalanan (km)
  final int driverFee; // Total upah supir (harian + uang jarak jauh)
  final int fuelCost; // Biaya bensin sesuai jarak tempuh

  RentalOrder({
    required this.id,
    required this.kodeOrders,
    required this.namaPemesan,
    required this.email,
    required this.noTelpon,
    required this.keterangan,
    required this.jemput,
    required this.tujuan,
    required this.status,
    required this.waktu,
    required this.car,
    this.driver,
    required this.pakaiSopir,
    required this.dariTanggal,
    required this.sampaiTanggal,
    required this.sewaPerhari,
    required this.totalHari,
    required this.totalHarga,
    this.bankPembayaran = 'BCA (0320943647 a/n Robby Prihandaya)',
    this.isTicket = false,
    this.ticketTitle,
    this.userId = '',
    this.driverId,
    this.driverTaskStatus = 'Menunggu Konfirmasi',
    this.paymentStatus = 'Lunas',
    this.buktiPembayaran,
    this.passengerCount = 1,
    this.seatNumbers,
    this.paymentMethodType = 'Transfer Bank',
    this.departureTime,
    this.distanceKm = 0,
    this.driverFee = 0,
    this.fuelCost = 0,
  });

  RentalOrder copyWith({
    int? id,
    String? kodeOrders,
    String? namaPemesan,
    String? email,
    String? noTelpon,
    String? keterangan,
    String? jemput,
    String? tujuan,
    String? status,
    DateTime? waktu,
    Car? car,
    Driver? driver,
    bool? pakaiSopir,
    DateTime? dariTanggal,
    DateTime? sampaiTanggal,
    int? sewaPerhari,
    int? totalHari,
    int? totalHarga,
    String? bankPembayaran,
    bool? isTicket,
    String? ticketTitle,
    String? userId,
    int? driverId,
    String? driverTaskStatus,
    String? paymentStatus,
    String? buktiPembayaran,
    int? passengerCount,
    String? seatNumbers,
    String? paymentMethodType,
    String? departureTime,
    int? distanceKm,
    int? driverFee,
    int? fuelCost,
  }) {
    return RentalOrder(
      id: id ?? this.id,
      kodeOrders: kodeOrders ?? this.kodeOrders,
      namaPemesan: namaPemesan ?? this.namaPemesan,
      email: email ?? this.email,
      noTelpon: noTelpon ?? this.noTelpon,
      keterangan: keterangan ?? this.keterangan,
      jemput: jemput ?? this.jemput,
      tujuan: tujuan ?? this.tujuan,
      status: status ?? this.status,
      waktu: waktu ?? this.waktu,
      car: car ?? this.car,
      driver: driver ?? this.driver,
      pakaiSopir: pakaiSopir ?? this.pakaiSopir,
      dariTanggal: dariTanggal ?? this.dariTanggal,
      sampaiTanggal: sampaiTanggal ?? this.sampaiTanggal,
      sewaPerhari: sewaPerhari ?? this.sewaPerhari,
      totalHari: totalHari ?? this.totalHari,
      totalHarga: totalHarga ?? this.totalHarga,
      bankPembayaran: bankPembayaran ?? this.bankPembayaran,
      isTicket: isTicket ?? this.isTicket,
      ticketTitle: ticketTitle ?? this.ticketTitle,
      userId: userId ?? this.userId,
      driverId: driverId ?? this.driverId,
      driverTaskStatus: driverTaskStatus ?? this.driverTaskStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      buktiPembayaran: buktiPembayaran ?? this.buktiPembayaran,
      passengerCount: passengerCount ?? this.passengerCount,
      seatNumbers: seatNumbers ?? this.seatNumbers,
      paymentMethodType: paymentMethodType ?? this.paymentMethodType,
      departureTime: departureTime ?? this.departureTime,
      distanceKm: distanceKm ?? this.distanceKm,
      driverFee: driverFee ?? this.driverFee,
      fuelCost: fuelCost ?? this.fuelCost,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kodeOrders': kodeOrders,
      'namaPemesan': namaPemesan,
      'email': email,
      'noTelpon': noTelpon,
      'keterangan': keterangan,
      'jemput': jemput,
      'tujuan': tujuan,
      'status': status,
      'waktu': waktu.toIso8601String(),
      'carId': car.id,
      'driverId': driverId ?? driver?.id,
      'pakaiSopir': pakaiSopir,
      'dariTanggal': dariTanggal.toIso8601String(),
      'sampaiTanggal': sampaiTanggal.toIso8601String(),
      'sewaPerhari': sewaPerhari,
      'totalHari': totalHari,
      'totalHarga': totalHarga,
      'bankPembayaran': bankPembayaran,
      'isTicket': isTicket,
      'ticketTitle': ticketTitle,
      'userId': userId,
      'driverTaskStatus': driverTaskStatus,
      'paymentStatus': paymentStatus,
      'buktiPembayaran': buktiPembayaran,
      'passengerCount': passengerCount,
      'seatNumbers': seatNumbers,
      'paymentMethodType': paymentMethodType,
      'departureTime': departureTime,
      'distanceKm': distanceKm,
      'driverFee': driverFee,
      'fuelCost': fuelCost,
    };
  }

  factory RentalOrder.fromJson(
    Map<String, dynamic> json, {
    required List<Car> cars,
    required List<Driver> drivers,
  }) {
    final carId = json['carId'] is int
        ? json['carId'] as int
        : int.tryParse(json['carId']?.toString() ?? '');
    final matchedCar = cars.firstWhere(
      (c) => c.id == carId,
      orElse: () => cars.first,
    );

    final drvId = json['driverId'] is int
        ? json['driverId'] as int
        : int.tryParse(json['driverId']?.toString() ?? '');
    Driver? matchedDriver;
    if (drvId != null) {
      final foundDrivers = drivers.where((d) => d.id == drvId);
      if (foundDrivers.isNotEmpty) {
        matchedDriver = foundDrivers.first;
      }
    }

    return RentalOrder(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      kodeOrders: json['kodeOrders'] as String? ?? '',
      namaPemesan: json['namaPemesan'] as String? ?? '',
      email: json['email'] as String? ?? '',
      noTelpon: json['noTelpon'] as String? ?? '',
      keterangan: json['keterangan'] as String? ?? '',
      jemput: json['jemput'] as String? ?? '',
      tujuan: json['tujuan'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      waktu: DateTime.tryParse(json['waktu']?.toString() ?? '') ?? DateTime.now(),
      car: matchedCar,
      driver: matchedDriver,
      pakaiSopir: json['pakaiSopir'] == true || json['pakaiSopir'] == 1 || json['pakaiSopir'] == '1',
      dariTanggal: DateTime.tryParse(json['dariTanggal']?.toString() ?? '') ?? DateTime.now(),
      sampaiTanggal: DateTime.tryParse(json['sampaiTanggal']?.toString() ?? '') ?? DateTime.now(),
      sewaPerhari: json['sewaPerhari'] is int
          ? json['sewaPerhari'] as int
          : int.tryParse(json['sewaPerhari']?.toString() ?? '0') ?? 0,
      totalHari: json['totalHari'] is int
          ? json['totalHari'] as int
          : int.tryParse(json['totalHari']?.toString() ?? '1') ?? 1,
      totalHarga: json['totalHarga'] is int
          ? json['totalHarga'] as int
          : int.tryParse(json['totalHarga']?.toString() ?? '0') ?? 0,
      bankPembayaran: json['bankPembayaran'] as String? ?? 'Transfer Bank (BCA)',
      isTicket: json['isTicket'] == true || json['isTicket'] == 1 || json['isTicket'] == '1',
      ticketTitle: json['ticketTitle'] as String?,
      userId: json['userId'] as String? ?? 'guest',
      driverId: drvId,
      driverTaskStatus: json['driverTaskStatus'] as String? ?? 'Menunggu Konfirmasi',
      paymentStatus: json['paymentStatus'] as String? ?? 'Menunggu Verifikasi',
      buktiPembayaran: json['buktiPembayaran'] as String?,
      passengerCount: json['passengerCount'] is int
          ? json['passengerCount'] as int
          : int.tryParse(json['passengerCount']?.toString() ?? '1') ?? 1,
      seatNumbers: json['seatNumbers'] as String?,
      paymentMethodType: json['paymentMethodType'] as String?,
      departureTime: json['departureTime'] as String?,
      distanceKm: json['distanceKm'] is int
          ? json['distanceKm'] as int
          : int.tryParse(json['distanceKm']?.toString() ?? '0') ?? 0,
      driverFee: json['driverFee'] is int
          ? json['driverFee'] as int
          : int.tryParse(json['driverFee']?.toString() ?? '0') ?? 0,
      fuelCost: json['fuelCost'] is int
          ? json['fuelCost'] as int
          : int.tryParse(json['fuelCost']?.toString() ?? '0') ?? 0,
    );
  }
}
