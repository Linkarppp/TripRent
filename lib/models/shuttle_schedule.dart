import '../data/route_cost_calculator.dart';

class ShuttleOutlet {
  final String id;
  final String name;
  final String city;
  final String address;

  const ShuttleOutlet({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
  });

  String get displayName => '$city - $name';
}

class ShuttleSchedule {
  final String id;
  final String routeTitle;
  final String originOutlet;
  final String destinationOutlet;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String vehicleName;
  final String vehicleType;
  final int price;
  final int totalSeats;
  final int availableSeats;
  final List<String> facilities;
  final List<int> occupiedSeats;

  const ShuttleSchedule({
    required this.id,
    required this.routeTitle,
    required this.originOutlet,
    required this.destinationOutlet,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.vehicleName,
    required this.vehicleType,
    required this.price,
    required this.totalSeats,
    required this.availableSeats,
    this.facilities = const [
      'AC Dingin',
      'Reclining Seat',
      'USB Charger',
      'Bagasi 20kg',
      'Air Mineral',
    ],
    this.occupiedSeats = const [],
  });

  int get hourInt {
    try {
      return int.parse(departureTime.split(':').first);
    } catch (_) {
      return 0;
    }
  }

  String get timeOfDayCategory {
    if (hourInt >= 5 && hourInt < 11) return 'Pagi';
    if (hourInt >= 11 && hourInt < 15) return 'Siang';
    if (hourInt >= 15 && hourInt < 18) return 'Sore';
    return 'Malam';
  }
}

class ShuttleDataHelper {
  static const List<ShuttleOutlet> outlets = [
    ShuttleOutlet(
      id: 'PDG-01',
      city: 'Padang',
      name: 'Pool Pusat Tunggul Hitam',
      address: 'Jl. Angkasa Puri No. 4, Padang Utara',
    ),
    ShuttleOutlet(
      id: 'BIM-01',
      city: 'Padang Pariaman',
      name: 'Bandara Internasional Minangkabau (BIM)',
      address: 'Lobi Kedatangan Terminal Bandara BIM',
    ),
    ShuttleOutlet(
      id: 'BKT-01',
      city: 'Bukittinggi',
      name: 'Pool Jam Gadang',
      address: 'Jl. Sudirman No. 18, Pusat Kota Bukittinggi',
    ),
    ShuttleOutlet(
      id: 'PYK-01',
      city: 'Payakumbuh',
      name: 'Pool Ngalau Indah',
      address: 'Jl. Soekarno Hatta No. 45, Payakumbuh',
    ),
    ShuttleOutlet(
      id: 'PDP-01',
      city: 'Padang Panjang',
      name: 'Rest Area Lembah Anai',
      address: 'Jl. Sutan Syahrir No. 12, Silaiang',
    ),
    ShuttleOutlet(
      id: 'SLK-01',
      city: 'Solok',
      name: 'Pool Danau Singkarak',
      address: 'Jl. Raya Solok - Padang Km 5',
    ),
    ShuttleOutlet(
      id: 'PRM-01',
      city: 'Pariaman',
      name: 'Pool Pantai Gandoriah',
      address: 'Jl. Sam Ratulangi No. 8, Pariaman',
    ),
    ShuttleOutlet(
      id: 'PKU-01',
      city: 'Pekanbaru',
      name: 'Pool Jl. Riau / Sudirman',
      address: 'Jl. Riau No. 88, Pekanbaru',
    ),
  ];

  static int estimateTravelMinutes(int distanceKm) {
    final avgSpeedKmh = distanceKm <= 35
        ? 40.0
        : (distanceKm <= 140 ? 45.0 : 52.0);
    final rawMinutes = (distanceKm / avgSpeedKmh * 60).round();
    final rounded = ((rawMinutes + 2) ~/ 5) * 5;
    return rounded < 20 ? 20 : rounded;
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes Menit';
    }
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (rem == 0) {
      return '$hours Jam';
    }
    return '$hours Jam $rem Menit';
  }

  static String _computeArrivalTime(String departureTime, int travelMinutes) {
    final parts = departureTime.split(':');
    final depHour = int.tryParse(parts[0]) ?? 0;
    final depMin = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final totalMins = (depHour * 60 + depMin + travelMinutes) % (24 * 60);
    final arrHour = (totalMins ~/ 60).toString().padLeft(2, '0');
    final arrMin = (totalMins % 60).toString().padLeft(2, '0');
    return '$arrHour:$arrMin';
  }

  static int estimateTicketPrice({
    required String origin,
    required String destination,
    required int distanceKm,
  }) {
    final lowerRoute = '${origin.toLowerCase()} ${destination.toLowerCase()}';
    final isAirport = lowerRoute.contains('bandara') ||
        lowerRoute.contains('bim') ||
        lowerRoute.contains('soekarno') ||
        lowerRoute.contains('kualanamu') ||
        lowerRoute.contains('kertajati') ||
        lowerRoute.contains('halim');

    final rawFare = 12000 + (distanceKm * 650);
    var roundedFare = ((rawFare + 2500) ~/ 5000) * 5000;
    if (roundedFare < 25000) {
      roundedFare = 25000;
    }
    if (isAirport) {
      roundedFare += 15000;
    }
    return roundedFare;
  }

  static List<ShuttleSchedule> getSchedules({
    required String origin,
    required String destination,
    required DateTime date,
    int passengers = 1,
  }) {
    final distanceKm = RouteCostCalculator.estimateDistanceKm(origin, destination);
    final travelMinutes = estimateTravelMinutes(distanceKm);
    final baseDuration = formatDuration(travelMinutes);
    final basePrice = estimateTicketPrice(
      origin: origin,
      destination: destination,
      distanceKm: distanceKm,
    );
    final route = '$origin ➔ $destination';

    final timeSlots = [
      ('06:30', 'Toyota HiAce Premio Executive', 'Executive', basePrice, 10, [1, 4]),
      ('08:00', 'Toyota HiAce Commuter Luxury', 'Luxury', basePrice + 5000, 12, [2, 3, 7]),
      ('09:30', 'Toyota HiAce Premio Executive', 'Executive', basePrice, 10, [5]),
      ('11:00', 'Toyota Innova Reborn VIP', 'VIP Shuttle', basePrice + 10000, 7, [1, 2]),
      ('13:30', 'Toyota HiAce Premio Executive', 'Executive', basePrice, 10, [3, 8]),
      ('15:00', 'Toyota HiAce Commuter Luxury', 'Luxury', basePrice + 5000, 12, [4, 6]),
      ('16:30', 'Toyota HiAce Premio Executive', 'Executive', basePrice, 10, [1, 2, 7]),
      ('18:00', 'Toyota Innova Reborn VIP', 'VIP Shuttle', basePrice + 10000, 7, [3]),
      ('19:30', 'Toyota HiAce Premio Night Express', 'Executive', basePrice, 10, [2, 5]),
      ('21:00', 'Toyota HiAce Luxury Night', 'Luxury', basePrice + 5000, 12, [1]),
    ];

    return timeSlots.map((slot) {
      final depTime = slot.$1;
      final arrTime = _computeArrivalTime(depTime, travelMinutes);
      final occupied = slot.$6;
      final total = slot.$5;
      final available = total - occupied.length;

      return ShuttleSchedule(
        id: 'SCH-${depTime.replaceAll(':', '')}',
        routeTitle: route,
        originOutlet: origin,
        destinationOutlet: destination,
        departureTime: depTime,
        arrivalTime: arrTime,
        duration: baseDuration,
        vehicleName: slot.$2,
        vehicleType: slot.$3,
        price: slot.$4,
        totalSeats: total,
        availableSeats: available,
        occupiedSeats: occupied,
        facilities: [
          'AC Dingin',
          'Reclining Seat',
          'USB Charger Port',
          'Bagasi 20kg',
          'Air Mineral',
          if (slot.$3 == 'VIP Shuttle') 'Snack Ringan',
        ],
      );
    }).where((s) => s.availableSeats >= passengers).toList();
  }
}
