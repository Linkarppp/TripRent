import 'dart:math' as math;
import '../models/car.dart';

/// Helper terpusat untuk menghitung estimasi jarak tempuh antar lokasi,
/// biaya bensin sesuai jarak tempuh, dan upah supir yang proporsional.
class RouteCostCalculator {
  /// Jarak default (km) jika salah satu lokasi tidak dikenali secara spesifik.
  static const int defaultCityDistanceKm = 25;
  static const int defaultIntercityDistanceKm = 60;

  /// Batas jarak dalam kota sebelum dikenakan uang jalan jarak jauh untuk supir.
  static const int driverFreeDistanceKm = 50;

  /// Tarif uang jalan tambahan supir per km di atas [driverFreeDistanceKm].
  static const int driverExtraPerKm = 1000;

  /// Koordinat perkiraan wilayah/kota populer pada dataset TripRent (lat, lng)
  /// untuk menghitung estimasi jarak jalan raya antar lokasi secara dinamis.
  static const Map<String, ({double lat, double lng})> _regionCoordinates = {
    // Sumatera Barat
    'bim': (lat: -0.7868, lng: 100.2804),
    'minangkabau': (lat: -0.7868, lng: 100.2804),
    'padang': (lat: -0.9471, lng: 100.4172),
    'tunggul hitam': (lat: -0.9022, lng: 100.3541),
    'teluk bayur': (lat: -1.0005, lng: 100.3772),
    'muaro': (lat: -0.9647, lng: 100.3558),
    'pariaman': (lat: -0.6264, lng: 100.1200),
    'gandoriah': (lat: -0.6264, lng: 100.1200),
    'padang panjang': (lat: -0.4648, lng: 100.4059),
    'bukittinggi': (lat: -0.3056, lng: 100.3692),
    'jam gadang': (lat: -0.3056, lng: 100.3692),
    'payakumbuh': (lat: -0.2202, lng: 100.6308),
    'harau': (lat: -0.1140, lng: 100.6650),
    'kelok': (lat: -0.0715, lng: 100.7030),
    'solok': (lat: -0.7905, lng: 100.6560),
    'singkarak': (lat: -0.6197, lng: 100.5425),
    'batusangkar': (lat: -0.4547, lng: 100.5924),
    'pagaruyung': (lat: -0.4718, lng: 100.6203),
    'maninjau': (lat: -0.3340, lng: 100.1846),
    'alahan panjang': (lat: -1.0772, lng: 100.7810),
    'sawahlunto': (lat: -0.6815, lng: 100.7795),
    'mandeh': (lat: -1.1890, lng: 100.4125),
    'painan': (lat: -1.3516, lng: 100.5761),
    'carocok': (lat: -1.3555, lng: 100.5690),
    'lubuk basung': (lat: -0.3283, lng: 100.0258),
    'simpang empat': (lat: 0.0882, lng: 99.8260),
    'lubuk sikaping': (lat: 0.1303, lng: 100.1695),
    'pulau punjung': (lat: -0.9678, lng: 101.4981),
    'sijunjung': (lat: -0.6926, lng: 100.9647),

    // Riau & Sumatera lainnya
    'pekanbaru': (lat: 0.5071, lng: 101.4478),
    'bangkinang': (lat: 0.3372, lng: 101.0230),
    'dumai': (lat: 1.6671, lng: 101.4432),
    'medan': (lat: 3.5952, lng: 98.6722),
    'kualanamu': (lat: 3.6422, lng: 98.8853),
    'palembang': (lat: -2.9761, lng: 104.7754),
    'lampung': (lat: -5.4292, lng: 105.2610),
    'jambi': (lat: -1.6101, lng: 103.6131),
    'bengkulu': (lat: -3.7928, lng: 102.2608),

    // Jawa Barat, Jabodetabek, Jawa
    'indramayu': (lat: -6.3276, lng: 108.3249),
    'jatibarang': (lat: -6.4725, lng: 108.3081),
    'karangampel': (lat: -6.4622, lng: 108.4526),
    'haurgeulis': (lat: -6.4628, lng: 107.9436),
    'balongan': (lat: -6.3578, lng: 108.3845),
    'cirebon': (lat: -6.7320, lng: 108.5523),
    'kertajati': (lat: -6.6476, lng: 108.1558),
    'bandung': (lat: -6.9175, lng: 107.6191),
    'jakarta': (lat: -6.2088, lng: 106.8456),
    'soekarno': (lat: -6.1256, lng: 106.6559),
    'halim': (lat: -6.2666, lng: 106.8911),
    'gambir': (lat: -6.1767, lng: 106.8306),
    'senen': (lat: -6.1749, lng: 106.8442),
    'bekasi': (lat: -6.2383, lng: 106.9756),
    'depok': (lat: -6.4025, lng: 106.7942),
    'bogor': (lat: -6.5971, lng: 106.8060),
    'tangerang': (lat: -6.3018, lng: 106.6531),
    'bsd': (lat: -6.3018, lng: 106.6531),
    'semarang': (lat: -6.9667, lng: 110.4167),
    'yogyakarta': (lat: -7.7956, lng: 110.3695),
    'solo': (lat: -7.5755, lng: 110.8243),
    'surabaya': (lat: -7.2575, lng: 112.7521),
    'malang': (lat: -7.9666, lng: 112.6326),
  };

  static ({double lat, double lng})? _findCoordinates(String locationText) {
    final lower = locationText.trim().toLowerCase();
    if (lower.isEmpty) return null;

    // Cocokkan keyword paling spesifik dulu (panjang string terpanjang)
    final entries = _regionCoordinates.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));
    for (final entry in entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Menghitung estimasi jarak tempuh jalan raya (km) antara penjemputan dan tujuan.
  static int estimateDistanceKm(String pickup, String destination) {
    final cleanPickup = pickup.trim().toLowerCase();
    final cleanDest = destination.trim().toLowerCase();

    if (cleanPickup.isEmpty || cleanDest.isEmpty) {
      return defaultCityDistanceKm;
    }

    if (cleanPickup == cleanDest) {
      return 10;
    }

    final pCoord = _findCoordinates(cleanPickup);
    final dCoord = _findCoordinates(cleanDest);

    if (pCoord == null || dCoord == null) {
      return defaultIntercityDistanceKm;
    }

    final straightKm = _haversineKm(pCoord.lat, pCoord.lng, dCoord.lat, dCoord.lng);
    // Faktor rute jalan raya ~1.3x jarak garis lurus, dibulatkan minimal 15 km
    final roadKm = (straightKm * 1.3).round();
    return roadKm < 15 ? defaultCityDistanceKm : roadKm;
  }

  static double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);

  /// Tarif bensin per km (Rp) disesuaikan dengan kelas & kapasitas armada.
  static int fuelRatePerKm(Car car) {
    final cat = CarCategory.normalize(car.category);
    if (cat == CarCategory.rombongan || cat == CarCategory.mewah) {
      return 2000; // Minibus / Luxury (~Rp 2.000/km)
    }
    if (cat == CarCategory.eksekutif || cat == CarCategory.tangguh) {
      return 1500; // Innova / SUV (~Rp 1.500/km)
    }
    return 1300; // MPV Keluarga / City Car (~Rp 1.300/km)
  }

  /// Biaya bensin total berdasarkan jarak tempuh (km).
  static int calculateFuelCost({
    required Car car,
    required int distanceKm,
  }) {
    if (distanceKm <= 0) return 0;
    return distanceKm * fuelRatePerKm(car);
  }

  /// Upah harian dasar supir (memastikan minimal Rp 200.000/hari untuk standar layak).
  static int effectiveDailyDriverWage(Car car) {
    return car.hargaSopir >= 200000 ? car.hargaSopir : 200000;
  }

  /// Tambahan uang jalan / jarak jauh supir jika jarak melebihi [driverFreeDistanceKm].
  static int calculateDriverDistanceAllowance(int distanceKm) {
    if (distanceKm <= driverFreeDistanceKm) return 0;
    return (distanceKm - driverFreeDistanceKm) * driverExtraPerKm;
  }

  /// Total upah supir = (upah harian × jumlah hari) + tambahan jarak jauh.
  static int calculateDriverWage({
    required Car car,
    required int rentalDays,
    required int distanceKm,
    required bool useDriver,
  }) {
    if (!useDriver) return 0;
    final days = rentalDays > 0 ? rentalDays : 1;
    final baseDaily = effectiveDailyDriverWage(car) * days;
    final distanceAllowance = calculateDriverDistanceAllowance(distanceKm);
    return baseDaily + distanceAllowance;
  }
}
