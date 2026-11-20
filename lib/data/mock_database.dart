import 'package:flutter/foundation.dart';
import '../models/car.dart';
import '../models/driver.dart';
import '../models/order.dart';
import '../models/company_profile.dart';
import '../models/user.dart';

class CustomerReview {
  final String name;
  final String location;
  final String quote;
  final String avatar;
  final double rating;

  const CustomerReview({
    required this.name,
    required this.location,
    required this.quote,
    required this.avatar,
    this.rating = 5.0,
  });
}

class BrandItem {
  final String name;
  final String logoText;

  const BrandItem({required this.name, required this.logoText});
}

class CategoryItem {
  final String name;
  final String countText;

  const CategoryItem({required this.name, required this.countText});
}

class TripRentStore extends ChangeNotifier {
  static final TripRentStore instance = TripRentStore._internal();
  TripRentStore._internal() {
    _initData();
  }

  factory TripRentStore() => instance;

  late List<Car> _cars;
  late List<Driver> _drivers;
  late List<RentalOrder> _orders;
  late CompanyProfile _companyProfile;
  late List<CustomerReview> _reviews;
  late List<BrandItem> _brands;

  List<Car> get cars => _cars;
  List<Driver> get drivers => _drivers;
  List<RentalOrder> get orders => _orders;
  CompanyProfile get companyProfile => _companyProfile;
  List<CustomerReview> get reviews => _reviews;
  List<BrandItem> get brands => _brands;

  /// The currently logged-in user. Set by AuthService after login.
  AppUser? currentUser;

  int get favoriteCount => _cars.where((c) => c.isFavorite).length;

  void toggleFavorite(int carId) {
    final idx = _cars.indexWhere((c) => c.id == carId);
    if (idx != -1) {
      final old = _cars[idx];
      _cars[idx] = old.copyWith(isFavorite: !old.isFavorite);
      notifyListeners();
    }
  }

  void _initData() {
    // Data from database/rental_mobil.sql (identitas, rb_rekening, modul)
    _companyProfile = CompanyProfile(
      namaWebsite: 'TripRent - Luxury Rent a Car',
      email: 'robby.prihandaya@gmail.com',
      noTelp: '0812-6777-1344',
      alamat: 'Jl. Angkasa Puri, Perundam 4, Tunggul Hitam, Padang Utara, Sumatera Barat',
      metaDeskripsi: 'Platform sewa dan titip kendaraan profesional di Padang, Jakarta, Bandung, Bukittinggi, Payakumbuh, Surabaya, dan Bali dengan armada terlengkap, supir bersertifikat, dan harga transparan.',
      bankAccounts: [
        BankAccount(
          id: 1,
          namaBank: 'BANK BCA (Bank Central Asia)',
          noRekening: '0320943647',
          pemilik: 'Robby Prihandaya',
        ),
        BankAccount(
          id: 2,
          namaBank: 'BANK BRI (Bank Rakyat Indonesia)',
          noRekening: '547601016142539',
          pemilik: 'Robby Prihandaya',
        ),
      ],
    );

    // Brands matching the "Browse by Brand" row in the photo
    _brands = const [
      BrandItem(name: 'Toyota', logoText: 'TY'),
      BrandItem(name: 'Honda', logoText: 'H'),
      BrandItem(name: 'Ford', logoText: 'FD'),
      BrandItem(name: 'BMW', logoText: 'BMW'),
      BrandItem(name: 'Mercedes-Benz', logoText: 'MB'),
      BrandItem(name: 'Audi', logoText: 'AUD'),
      BrandItem(name: 'Chevrolet', logoText: 'CH'),
      BrandItem(name: 'Nissan', logoText: 'NIS'),
      BrandItem(name: 'Volkswagen', logoText: 'VW'),
      BrandItem(name: 'Lamborghini', logoText: 'LMB'),
      BrandItem(name: 'Bentley', logoText: 'BTL'),
    ];

    // Reviews matching "What Our Customers Say" in the photo
    _reviews = const [
      CustomerReview(
        name: 'Michael T.',
        location: 'New York, NY / Padang',
        quote: 'Found my dream car with TripRent! The process was smooth, transparent, and the car quality is excellent. Highly recommended!',
        avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=200&q=80',
        rating: 5.0,
      ),
      CustomerReview(
        name: 'Sarah L.',
        location: 'Los Angeles, CA / Jakarta',
        quote: 'Great selection of cars and amazing customer service. They helped me get financing quickly and made the whole experience easy.',
        avatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200&q=80',
        rating: 5.0,
      ),
      CustomerReview(
        name: 'David K.',
        location: 'Chicago, IL / Bukittinggi',
        quote: 'Sold / rented my car in just 2 days through TripRent. Got a great price and didn\'t have to deal with any hassle. Fantastic platform!',
        avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
        rating: 5.0,
      ),
      CustomerReview(
        name: 'Made Putut Wijaya',
        location: 'Padang - Bukittinggi',
        quote: 'Layanan sewa Bentley dan sopir sangat profesional. Perjalanan dinas tamu VIP dari bandara BIM berjalan sempurna dan tepat waktu.',
        avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80',
        rating: 5.0,
      ),
    ];

    // Drivers from database `sopir` table
    _drivers = [
      Driver(
        id: 1,
        nama: 'Robby Prihandaya',
        jenisKelamin: 'Laki-laki',
        tempatLahir: 'Padang',
        tanggalLahir: '1989-05-06',
        alamat: 'Jl. Angkasa Puri, Perundam 4, Tunggul Hitam, Padang',
        keterangan: 'Driver senior berlisensi SIM A & B1, ramah, menguasai seluruh rute wisata Sumatera Barat & Jabodetabek.',
        foto: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
        rating: 4.95,
        totalPerjalanan: 184,
        tersedia: true,
        noHp: '0812-6777-1344',
      ),
      Driver(
        id: 2,
        nama: 'Dewiit Safitri',
        jenisKelamin: 'Perempuan',
        tempatLahir: 'Payakumbuh',
        tanggalLahir: '1989-02-12',
        alamat: 'Jl. Linggar Jati 2, Perupuk Tabing, Padang',
        keterangan: 'Driver berpengalaman untuk perjalanan VIP dan keluarga, tepat waktu dan sangat teliti.',
        foto: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80',
        rating: 4.88,
        totalPerjalanan: 142,
        tersedia: true,
        noHp: '0852-3456-9988',
      ),
    ];

    // Cars list: Contains the EXACT featured cars from the photo + the database cars from rental_mobil.sql!
    _cars = [
      // 1. Photo Featured Listing 1: 2021 BMW 3 Series
      Car(
        id: 101,
        nama: '2021 BMW 3 Series',
        namaSeo: '2021-bmw-3-series',
        hargaSewa: 650000,
        hargaSopir: 150000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '2000 cc Turbo',
        tahun: '2021',
        kapasitas: '5 Orang',
        stok: 3,
        keterangan: 'Sedan mewah sporty generasi terbaru BMW Seri 3 dengan performa presisi, fitur iDrive 7, asisten berkendara aktif, dan kabin berbalut kulit premium.',
        gambarUtama: 'https://images.unsplash.com/photo-1555215695-3004980ad54e?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.95,
        transmisi: 'Automatic',
        brand: 'BMW',
        trim: '330i xDrive Sedan',
        mileage: '28,100 mi',
        fuelType: 'Gasoline',
        location: 'New York, NY / Jakarta',
        hits: 240,
        isFavorite: true,
        detailImages: [
          'https://images.unsplash.com/photo-1555215695-3004980ad54e?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 2. Photo Featured Listing 2: 2020 Mercedes-Benz C-Class
      Car(
        id: 102,
        nama: '2020 Mercedes-Benz C-Class',
        namaSeo: '2020-mercedes-benz-c-class',
        hargaSewa: 700000,
        hargaSopir: 150000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '2000 cc Turbo',
        tahun: '2020',
        kapasitas: '5 Orang',
        stok: 2,
        keterangan: 'Kemewahan paripurna Mercedes-Benz C-Class dengan suspensi halus, panoramic sunroof, sistem audio Burmester surround, dan ambient lighting 64 warna.',
        gambarUtama: 'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.9,
        transmisi: 'Automatic',
        brand: 'Mercedes-Benz',
        trim: 'C-Class C 300',
        mileage: '31,200 mi',
        fuelType: 'Gasoline',
        location: 'Los Angeles, CA / Padang',
        hits: 198,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 3. Photo Featured Listing 3: 2019 Toyota RAV4
      Car(
        id: 103,
        nama: '2019 Toyota RAV4',
        namaSeo: '2019-toyota-rav4',
        hargaSewa: 500000,
        hargaSopir: 120000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '2500 cc Dynamic Force',
        tahun: '2019',
        kapasitas: '5 Orang',
        stok: 4,
        keterangan: 'SUV tangguh segala medan dengan efisiensi bahan bakar impresif, ruang bagasi luas, penggerak AWD, dan Toyota Safety Sense 2.0.',
        gambarUtama: 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=800&q=80',
        category: 'SUV',
        rating: 4.85,
        transmisi: 'Automatic',
        brand: 'Toyota',
        trim: 'XLE AWD',
        mileage: '41,000 mi',
        fuelType: 'Gasoline',
        location: 'Chicago, IL / Bukittinggi',
        hits: 175,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 4. Photo Featured Listing 4: 2022 Honda Accord
      Car(
        id: 104,
        nama: '2022 Honda Accord',
        namaSeo: '2022-honda-accord',
        hargaSewa: 550000,
        hargaSopir: 120000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '1500 cc VTEC Turbo',
        tahun: '2022',
        kapasitas: '5 Orang',
        stok: 3,
        keterangan: 'Sedan eksekutif berjiwa sporty dengan tenaga responsif 190 HP, kabin ekstra senyap, Apple CarPlay nirkabel, dan Honda SENSING.',
        gambarUtama: 'https://images.unsplash.com/photo-1606016159991-d45667e4dd3d?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.88,
        transmisi: 'Automatic',
        brand: 'Honda',
        trim: 'Sport 1.5T',
        mileage: '18,700 mi',
        fuelType: 'Gasoline',
        location: 'Houston, TX / Payakumbuh',
        hits: 160,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1606016159991-d45667e4dd3d?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 5. Photo Featured Listing 5: 2021 Audi A4
      Car(
        id: 105,
        nama: '2021 Audi A4',
        namaSeo: '2021-audi-a4',
        hargaSewa: 680000,
        hargaSopir: 150000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '2000 cc TFSI Quattro',
        tahun: '2021',
        kapasitas: '5 Orang',
        stok: 2,
        keterangan: 'Sedan teknologi tinggi dari Audi dengan sistem penggerak legendaris quattro all-wheel drive, virtual cockpit digital, dan desain lampu LED Matrix yang memukau.',
        gambarUtama: 'https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.92,
        transmisi: 'Automatic',
        brand: 'Audi',
        trim: 'Premium Plus',
        mileage: '22,100 mi',
        fuelType: 'Gasoline',
        location: 'Miami, FL / Bali',
        hits: 210,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 6. Database rental_mobil.sql: id 51 - Lamborghini Huracan
      Car(
        id: 51,
        nama: 'Lamborghini Huracan',
        namaSeo: 'lamborghini-huracan',
        hargaSewa: 600000,
        hargaSopir: 250000,
        durasi: 1,
        termasuk: 'Mobil Saja',
        mesin: '10000 cc V10',
        tahun: '2018',
        kapasitas: '2 Orang',
        stok: 3,
        keterangan: 'Supercar performa tinggi dengan mesin bertenaga buas, interior balap eksklusif, transmisi dual-clutch, dan aerodinamika agresif.',
        gambarUtama: 'https://images.unsplash.com/photo-1544829099-b9a0c07fad1a?auto=format&fit=crop&w=800&q=80',
        category: 'Supercar',
        rating: 5.0,
        transmisi: 'Dual-Clutch Auto',
        brand: 'Lamborghini',
        trim: 'LP 610-4 Spyder',
        mileage: '12,400 km',
        fuelType: 'Gasoline',
        location: 'Padang, Sumatera Barat',
        hits: 142,
        isFavorite: true,
        detailImages: [
          'https://images.unsplash.com/photo-1544829099-b9a0c07fad1a?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 7. Database rental_mobil.sql: id 52 - Lykan Hypersport
      Car(
        id: 52,
        nama: 'Lykan Hypersport',
        namaSeo: 'lykan-hypersport',
        hargaSewa: 700000,
        hargaSopir: 250000,
        durasi: 1,
        termasuk: 'Mobil Saja',
        mesin: '11000 cc Twin Turbo',
        tahun: '2018',
        kapasitas: '2 Orang',
        stok: 2,
        keterangan: 'Hypercar legendaris bernuansa futuristik dengan lampu depan berhiaskan berlian dan pintu reverse dihedral door yang spektakuler.',
        gambarUtama: 'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
        category: 'Supercar',
        rating: 4.95,
        transmisi: 'Sequential 6-Speed',
        brand: 'Lykan',
        trim: 'Hypersport Exclusive',
        mileage: '8,500 km',
        fuelType: 'Gasoline',
        location: 'Jakarta Selatan',
        hits: 98,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 8. Database rental_mobil.sql: id 30 - Bentley Phantom
      Car(
        id: 30,
        nama: 'Bentley Phantom',
        namaSeo: 'bentley-phantom',
        hargaSewa: 250000,
        hargaSopir: 105000,
        durasi: 2,
        termasuk: 'Mobil + BBM',
        mesin: '3500 cc Twin Turbo',
        tahun: '2017',
        kapasitas: '5 Orang',
        stok: 2,
        keterangan: 'Sedan ultra-mewah dengan kabin kedap suara mutlak, jok kulit nappa hand-stitched, serta suspensi udara lembut layaknya melayang di atas awan.',
        gambarUtama: 'https://images.unsplash.com/photo-1563720223185-11003d516935?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.9,
        transmisi: 'Automatic',
        brand: 'Bentley',
        trim: 'Mulliner Edition',
        mileage: '34,000 km',
        fuelType: 'Gasoline',
        location: 'Padang, Sumatera Barat',
        hits: 78,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1563720223185-11003d516935?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 9. Database rental_mobil.sql: id 28 - Mobilo Espano Sportivo
      Car(
        id: 28,
        nama: 'Mobilo Espano Sportivo',
        namaSeo: 'mobilo-espano-sportivo',
        hargaSewa: 350000,
        hargaSopir: 125000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '6000 cc V8',
        tahun: '2014',
        kapasitas: '2 Orang',
        stok: 1,
        keterangan: 'Coupe sporty dengan akselerasi responsif dan handling tajam, cocok untuk kebutuhan jalan-jalan prestisius dan photoshoot.',
        gambarUtama: 'https://images.unsplash.com/photo-1508974239320-0a029497e820?auto=format&fit=crop&w=800&q=80',
        category: 'Coupe',
        rating: 4.85,
        transmisi: 'Automatic',
        brand: 'Ford',
        trim: 'Sportivo GT',
        mileage: '54,000 km',
        fuelType: 'Gasoline',
        location: 'Payakumbuh, Sumatera Barat',
        hits: 81,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1508974239320-0a029497e820?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 10. Database rental_mobil.sql: id 50 - Sed Do Eiusmod Temporaa
      Car(
        id: 50,
        nama: 'Sed Do Eiusmod Temporaa',
        namaSeo: '--sed-do-eiusmod-temporaa',
        hargaSewa: 400000,
        hargaSopir: 150000,
        durasi: 2,
        termasuk: 'Mobil + BBM',
        mesin: '4000 cc Executive',
        tahun: '2016',
        kapasitas: '4 Orang',
        stok: 1,
        keterangan: 'Sedan eksekutif modern lengkap dengan fitur keselamatan komprehensif, cruise control, dan hiburan multimedia premium.',
        gambarUtama: 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
        category: 'Sedan',
        rating: 4.8,
        transmisi: 'Automatic',
        brand: 'BMW',
        trim: 'Executive Saloon',
        mileage: '42,000 km',
        fuelType: 'Gasoline',
        location: 'Padang, Sumatera Barat',
        hits: 52,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 11. Database rental_mobil.sql: id 31 - Excepteur Sint
      Car(
        id: 31,
        nama: 'Excepteur Sint (SUV)',
        namaSeo: 'excepteur-sint',
        hargaSewa: 300000,
        hargaSopir: 100000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '5500 cc V6',
        tahun: '2015',
        kapasitas: '6 Orang',
        stok: 2,
        keterangan: 'SUV keluarga berukuran besar yang lega, suspensi kokoh di jalan perbukitan Sumatera Barat, dan bagasi yang sangat lapang.',
        gambarUtama: 'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=800&q=80',
        category: 'SUV',
        rating: 4.75,
        transmisi: 'Automatic',
        brand: 'Toyota',
        trim: 'VX 4x4 High',
        mileage: '65,000 km',
        fuelType: 'Gasoline',
        location: 'Padang Utara',
        hits: 64,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1519641471654-76ce0107ad1b?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 12. Database rental_mobil.sql: id 29 - Non Proident
      Car(
        id: 29,
        nama: 'Non Proident (Family Van)',
        namaSeo: 'non-proident',
        hargaSewa: 200000,
        hargaSopir: 145000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '4500 cc',
        tahun: '2007',
        kapasitas: '8 Orang',
        stok: 3,
        keterangan: 'Minivan lapang kapasitas 8 penumpang, AC double blower dingin, sangat hemat bahan bakar untuk liburan rombongan keluarga.',
        gambarUtama: 'https://images.unsplash.com/photo-1525609004556-c46c7d6cf023?auto=format&fit=crop&w=800&q=80',
        category: 'Van',
        rating: 4.7,
        transmisi: 'Manual',
        brand: 'Toyota',
        trim: 'Touring Commuter',
        mileage: '88,000 km',
        fuelType: 'Gasoline',
        location: 'Bukittinggi, Sumatera Barat',
        hits: 74,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1525609004556-c46c7d6cf023?auto=format&fit=crop&w=800&q=80',
        ],
      ),

      // 13. Database rental_mobil.sql: id 41 - Occaecat Cupidatat
      Car(
        id: 41,
        nama: 'Occaecat Cupidatat (Convertible)',
        namaSeo: 'occaecat-cupidatat',
        hargaSewa: 400000,
        hargaSopir: 120000,
        durasi: 1,
        termasuk: 'Mobil + BBM',
        mesin: '5000 cc',
        tahun: '2016',
        kapasitas: '2 Orang',
        stok: 1,
        keterangan: 'Roadster convertible elegan beratap terbuka, memberikan sensasi berkendara menyusuri garis pantai dan pemandangan pegunungan.',
        gambarUtama: 'https://images.unsplash.com/photo-1542282088-72c9c27ed0cd?auto=format&fit=crop&w=800&q=80',
        category: 'Convertible',
        rating: 4.9,
        transmisi: 'Automatic',
        brand: 'Audi',
        trim: 'Cabriolet S-Line',
        mileage: '38,000 km',
        fuelType: 'Gasoline',
        location: 'Payakumbuh',
        hits: 195,
        isFavorite: false,
        detailImages: [
          'https://images.unsplash.com/photo-1542282088-72c9c27ed0cd?auto=format&fit=crop&w=800&q=80',
        ],
      ),
    ];

    // Orders from database `orders` and `orders_detail` tables
    _orders = [
      RentalOrder(
        id: 10,
        kodeOrders: 'TRX-20180802090405',
        namaPemesan: 'Made Putut Wijaya',
        email: 'made.putut@gmail.com',
        noTelpon: '082309881234',
        keterangan: 'Secepatnya ya, untuk keperluan kunjungan bisnis dinas.',
        jemput: 'Jl. Begini Begono No. 12, Padang',
        tujuan: 'Jl. Merdeka Bintara, Bukittinggi',
        status: 'Proses',
        waktu: DateTime(2026, 8, 2),
        car: _cars.firstWhere((c) => c.id == 30),
        driver: _drivers[0],
        pakaiSopir: true,
        dariTanggal: DateTime(2026, 8, 2),
        sampaiTanggal: DateTime(2026, 8, 4),
        sewaPerhari: 250000,
        totalHari: 2,
        totalHarga: 710000,
      ),
      RentalOrder(
        id: 14,
        kodeOrders: 'TRX-20190223090148',
        namaPemesan: 'Dewiit Safitri',
        email: 'dewiit.safitri@gmail.com',
        noTelpon: '085234569988',
        keterangan: 'Pemesanan lepas kunci untuk acara keluarga.',
        jemput: 'Jl. Insyur Soekarno No. 45',
        tujuan: 'Jl. Juanda Raya',
        status: 'Proses',
        waktu: DateTime(2026, 2, 23),
        car: _cars.firstWhere((c) => c.id == 103),
        driver: null,
        pakaiSopir: false,
        dariTanggal: DateTime(2026, 2, 23),
        sampaiTanggal: DateTime(2026, 2, 25),
        sewaPerhari: 500000,
        totalHari: 2,
        totalHarga: 1000000,
      ),
      RentalOrder(
        id: 7,
        kodeOrders: 'TRX-20180627061400',
        namaPemesan: 'Robby Prihandaya',
        email: 'robby.prihandaya@gmail.com',
        noTelpon: '081267771344',
        keterangan: 'Butuh cepat untuk antar tamu VIP dari bandara BIM.',
        jemput: 'Bandara Internasional Minangkabau (BIM)',
        tujuan: 'Transmart Padang',
        status: 'Selesai',
        waktu: DateTime(2026, 6, 27),
        car: _cars.firstWhere((c) => c.id == 101),
        driver: _drivers[0],
        pakaiSopir: true,
        dariTanggal: DateTime(2026, 6, 27),
        sampaiTanggal: DateTime(2026, 6, 28),
        sewaPerhari: 650000,
        totalHari: 1,
        totalHarga: 800000,
      ),
      RentalOrder(
        id: 15,
        kodeOrders: 'TRX-20190223090509',
        namaPemesan: 'Muhammad Arsenio',
        email: 'muhammad.arsenio@gmail.com',
        noTelpon: '088812445677',
        keterangan: 'Penyewaan weekend trip.',
        jemput: 'Jl. Gumarang Jaya No. 8',
        tujuan: 'Pantai Carocok Painan',
        status: 'Pending',
        waktu: DateTime(2026, 2, 23),
        car: _cars.firstWhere((c) => c.id == 41),
        driver: null,
        pakaiSopir: false,
        dariTanggal: DateTime(2026, 2, 23),
        sampaiTanggal: DateTime(2026, 2, 25),
        sewaPerhari: 400000,
        totalHari: 2,
        totalHarga: 800000,
      ),
    ];
  }

  void addOrder(RentalOrder newOrder) {
    _orders.insert(0, newOrder);
    notifyListeners();
  }

  void updateOrderStatus(String orderCode, String newStatus) {
    final index = _orders.indexWhere((o) => o.kodeOrders == orderCode);
    if (index != -1) {
      final old = _orders[index];
      _orders[index] = RentalOrder(
        id: old.id,
        kodeOrders: old.kodeOrders,
        namaPemesan: old.namaPemesan,
        email: old.email,
        noTelpon: old.noTelpon,
        keterangan: old.keterangan,
        jemput: old.jemput,
        tujuan: old.tujuan,
        status: newStatus,
        waktu: old.waktu,
        car: old.car,
        driver: old.driver,
        pakaiSopir: old.pakaiSopir,
        dariTanggal: old.dariTanggal,
        sampaiTanggal: old.sampaiTanggal,
        sewaPerhari: old.sewaPerhari,
        totalHari: old.totalHari,
        totalHarga: old.totalHarga,
        bankPembayaran: old.bankPembayaran,
      );
      notifyListeners();
    }
  }
}
