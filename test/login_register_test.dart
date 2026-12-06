import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_rent/data/mock_database.dart';
import 'package:trip_rent/main.dart';
import 'package:trip_rent/models/driver.dart';
import 'package:trip_rent/models/order.dart';
import 'package:trip_rent/screens/login_screen.dart';
import 'package:trip_rent/screens/orders_screen.dart';
import 'package:trip_rent/screens/profile_screen.dart';
import 'package:trip_rent/screens/register_screen.dart';
import 'package:trip_rent/screens/user/user_dashboard.dart';

final Uint8List _transparentPng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _MockHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _MockHttpClientResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_transparentPng).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    HttpOverrides.global = _TestHttpOverrides();
  });

  setUp(() {
    TripRentStore.instance.logout();
  });

  testWidgets('App opens on Beranda by default and user is not logged in', (tester) async {
    await tester.pumpWidget(const TripRentApp());
    await tester.pump(const Duration(milliseconds: 500));

    // Must show Beranda and TripRent Luxury
    expect(find.text('TripRent Luxury'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget); // Guest login button on top bar
    expect(TripRentStore.instance.isLoggedIn, isFalse);
  });

  testWidgets('LoginScreen shows option to Register and can navigate to RegisterScreen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('Masuk ke TripRent'), findsOneWidget);
    expect(find.text('Belum punya akun TripRent?'), findsOneWidget);
    expect(find.text('Daftar Akun Baru (Register)'), findsOneWidget);

    // Tap Daftar Akun Baru
    await tester.ensureVisible(find.text('Daftar Akun Baru (Register)'));
    await tester.tap(find.text('Daftar Akun Baru (Register)'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Buat Akun TripRent'), findsOneWidget);
    expect(find.text('Sudah punya akun? '), findsOneWidget);
  });

  test('TripRentStore authentication logic (register, login, logout)', () {
    final store = TripRentStore.instance;

    // Initially logged out
    store.logout();
    expect(store.isLoggedIn, isFalse);

    // Register a new user
    final regResult = store.register(
      namaLengkap: 'Budi Santoso',
      email: 'budi.santoso@gmail.com',
      noTelp: '081299887766',
      password: 'password123',
    );

    expect(regResult.success, isTrue);
    expect(store.isLoggedIn, isTrue);
    expect(store.currentUser?.namaLengkap, equals('Budi Santoso'));

    // Logout
    store.logout();
    expect(store.isLoggedIn, isFalse);

    // Login with registered user
    final loginResult = store.login(
      identifier: 'budi.santoso@gmail.com',
      password: 'password123',
    );
    expect(loginResult.success, isTrue);
    expect(store.isLoggedIn, isTrue);
    expect(store.currentUser?.email, equals('budi.santoso@gmail.com'));

    // Wrong password test
    store.logout();
    final failResult = store.login(
      identifier: 'budi.santoso@gmail.com',
      password: 'wrongpassword',
    );
    expect(failResult.success, isFalse);
    expect(store.isLoggedIn, isFalse);
  });

  test('Self-registration supports custom username, all roles (user/driver/admin), and phone/username login', () {
    final store = TripRentStore.instance;

    // 1. Register as regular user whose email contains "admin" -> must still be role user (not admin)
    final userReg = store.register(
      namaLengkap: 'Andi Admini',
      username: 'andi_custom',
      email: 'andi.admin@example.com',
      noTelp: '0813-5555-0001',
      password: 'secret123',
      role: 'user',
    );
    expect(userReg.success, isTrue);
    expect(store.currentUser?.role, equals('user'));
    expect(store.currentUser?.isAdmin, isFalse);
    expect(store.currentUser?.username, equals('andi_custom'));

    store.logout();
    final loginByUsername = store.login(identifier: 'andi_custom', password: 'secret123');
    expect(loginByUsername.success, isTrue);
    expect(loginByUsername.user?.email, equals('andi.admin@example.com'));

    store.logout();
    final loginByPhone = store.login(identifier: '081355550001', password: 'secret123');
    expect(loginByPhone.success, isTrue);
    expect(loginByPhone.user?.username, equals('andi_custom'));

    // 2. Register as self-made Driver -> automatically gets own Driver profile
    store.logout();
    final driverReg = store.register(
      namaLengkap: 'Joko Supir Mandiri',
      username: 'joko_driver',
      email: 'joko.driver@example.com',
      noTelp: '0813-5555-0002',
      noSim: 'SIM B1 Umum 998877',
      password: 'driverpass123',
      role: 'driver',
    );
    expect(driverReg.success, isTrue);
    expect(store.currentUser?.role, equals('driver'));
    expect(store.currentDriver, isNotNull);
    expect(store.currentDriver?.nama, equals('Joko Supir Mandiri'));
    expect(store.currentDriver?.noSim, equals('SIM B1 Umum 998877'));

    store.logout();
    final driverLogin = store.login(identifier: 'joko_driver', password: 'driverpass123');
    expect(driverLogin.success, isTrue);
    expect(store.currentDriver?.nama, equals('Joko Supir Mandiri'));

    // 3. Register as self-made Admin
    store.logout();
    final adminReg = store.register(
      namaLengkap: 'Rina Pengelola',
      username: 'rina_admin',
      email: 'rina.pengelola@example.com',
      noTelp: '0813-5555-0003',
      password: 'adminpass123',
      role: 'admin',
    );
    expect(adminReg.success, isTrue);
    expect(store.currentUser?.role, equals('admin'));
    expect(store.currentUser?.isAdmin, isTrue);

    store.logout();
    final adminLogin = store.login(identifier: 'rina_admin', password: 'adminpass123');
    expect(adminLogin.success, isTrue);
    expect(adminLogin.user?.isAdmin, isTrue);
  });

  testWidgets('Public RegisterScreen registers customer with custom username and Admin-created driver logs in cleanly', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // 1. Public RegisterScreen is exclusively for Pelanggan (User)
    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daftar Sebagai'), findsNothing);
    expect(find.textContaining('khusus untuk akun Pelanggan'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan nama lengkap Anda'), 'Surya Pelanggan');
    await tester.enterText(find.widgetWithText(TextFormField, 'contoh: budi_santoso'), 'surya_user');
    await tester.enterText(find.widgetWithText(TextFormField, 'nama@domain.com'), 'surya.user@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '0812-xxxx-xxxx'), '081277776666');
    await tester.enterText(find.widgetWithText(TextFormField, 'Minimal 6 karakter'), 'rahasia123');
    await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi kata sandi di atas'), 'rahasia123');

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Setelah registrasi berhasil, belum langsung login dan diarahkan ke LoginScreen
    expect(TripRentStore.instance.isLoggedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(UserDashboard), findsNothing);
    expect(find.text('surya_user'), findsOneWidget);

    // 2. Login lewat LoginScreen memakai akun yang baru diregistrasikan (username sudah terisi)
    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'rahasia123');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(UserDashboard), findsOneWidget);
    expect(TripRentStore.instance.currentUser?.role, equals('user'));
    expect(TripRentStore.instance.currentUser?.username, equals('surya_user'));
    expect(TripRentStore.instance.currentUser?.email, equals('surya.user@example.com'));

    // 2b. Uji alur LoginScreen -> Daftar Akun Baru -> kembali ke LoginScreen dengan akun baru terisi
    TripRentStore.instance.logout();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Daftar Akun Baru (Register)'));
    await tester.tap(find.text('Daftar Akun Baru (Register)'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan nama lengkap Anda'), 'Dina Baru');
    await tester.enterText(find.widgetWithText(TextFormField, 'nama@domain.com'), 'dina.baru@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '0812-xxxx-xxxx'), '081299990000');
    await tester.enterText(find.widgetWithText(TextFormField, 'Minimal 6 karakter'), 'dinapass123');
    await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi kata sandi di atas'), 'dinapass123');

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(TripRentStore.instance.isLoggedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('dina.baru@example.com'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'dinapass123');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(UserDashboard), findsOneWidget);
    expect(TripRentStore.instance.currentUser?.email, equals('dina.baru@example.com'));

    // 3. Admin creates a dedicated Driver account with custom username/password -> Driver logs in via LoginScreen
    TripRentStore.instance.logout();
    TripRentStore.instance.addDriver(
      Driver(
        id: 777,
        nama: 'Pak Hadi Supir',
        jenisKelamin: 'Laki-laki',
        tempatLahir: 'Padang',
        tanggalLahir: '1988-04-10',
        alamat: 'Jl. Khatib Sulaiman, Padang',
        keterangan: 'SIM B1 Umum',
        foto: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
        noHp: '0812-3333-4444',
      ),
      username: 'hadi_supir',
      password: 'hadipass123',
    );

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'email@domain.com, username, atau 08xx'), 'hadi_supir');
    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'hadipass123');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(TripRentStore.instance.currentUser?.role, equals('driver'));
    expect(TripRentStore.instance.currentDriver?.nama, equals('Pak Hadi Supir'));
  });

  testWidgets('Guest sees 0 orders before login, and each user sees only their own orders', (tester) async {
    final store = TripRentStore.instance;
    store.logout();

    // 1. Before login: userOrders must be empty (not showing 7 seeded orders)
    expect(store.isLoggedIn, isFalse);
    expect(store.userOrders, isEmpty);

    await tester.pumpWidget(
      const MaterialApp(
        home: OrdersScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum Ada Pesanan'), findsOneWidget);
    expect(find.text('Masuk / Daftar'), findsOneWidget);
    expect(find.text('SHU-20261120083015'), findsNothing);

    // 2. User A registers -> sees 0 orders initially
    final regA = store.register(
      namaLengkap: 'User Sama',
      username: 'user_a_iso',
      email: 'usera.iso@example.com',
      noTelp: '081900001111',
      password: 'passwordA',
    );
    expect(regA.success, isTrue);
    final userAId = store.currentUser!.id;
    expect(store.userOrders, isEmpty);

    // User A places an order
    store.addOrder(
      RentalOrder(
        id: 7001,
        kodeOrders: 'TRX-USERA-7001',
        namaPemesan: 'User Sama',
        email: 'usera.iso@example.com',
        noTelpon: '081900001111',
        keterangan: 'Sewa mobil User A',
        jemput: 'Padang',
        tujuan: 'Bukittinggi',
        status: 'Proses',
        waktu: DateTime.now(),
        car: store.cars.first,
        pakaiSopir: false,
        dariTanggal: DateTime.now(),
        sampaiTanggal: DateTime.now().add(const Duration(days: 1)),
        sewaPerhari: 350000,
        totalHari: 1,
        totalHarga: 350000,
        userId: userAId,
      ),
    );
    expect(store.userOrders.length, equals(1));
    expect(store.userOrders.first.kodeOrders, equals('TRX-USERA-7001'));

    // 3. User B registers (even with the exact same name!) -> sees 0 orders (does NOT see User A's order)
    store.logout();
    expect(store.userOrders, isEmpty);

    final regB = store.register(
      namaLengkap: 'User Sama',
      username: 'user_b_iso',
      email: 'userb.iso@example.com',
      noTelp: '081900002222',
      password: 'passwordB',
    );
    expect(regB.success, isTrue);
    final userBId = store.currentUser!.id;
    expect(store.userOrders, isEmpty);

    // User B places their own order
    store.addOrder(
      RentalOrder(
        id: 7002,
        kodeOrders: 'TRX-USERB-7002',
        namaPemesan: 'User Sama',
        email: 'userb.iso@example.com',
        noTelpon: '081900002222',
        keterangan: 'Sewa mobil User B',
        jemput: 'Padang',
        tujuan: 'Payakumbuh',
        status: 'Proses',
        waktu: DateTime.now(),
        car: store.cars.first,
        pakaiSopir: false,
        dariTanggal: DateTime.now(),
        sampaiTanggal: DateTime.now().add(const Duration(days: 1)),
        sewaPerhari: 350000,
        totalHari: 1,
        totalHarga: 350000,
        userId: userBId,
      ),
    );
    expect(store.userOrders.length, equals(1));
    expect(store.userOrders.first.kodeOrders, equals('TRX-USERB-7002'));

    // 4. Switch back to User A -> sees ONLY User A's order
    store.logout();
    store.login(identifier: 'user_a_iso', password: 'passwordA');
    expect(store.userOrders.length, equals(1));
    expect(store.userOrders.first.kodeOrders, equals('TRX-USERA-7001'));
  });

  testWidgets('Newly registered user has no automatic male photo and shows default person icon', (tester) async {
    final store = TripRentStore.instance;
    store.logout();

    final reg = store.register(
      namaLengkap: 'Siti Aisyah',
      username: 'siti_aisyah',
      email: 'siti.aisyah@example.com',
      noTelp: '081211112222',
      password: 'password123',
    );
    expect(reg.success, isTrue);
    expect(store.currentUser?.foto, isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.person_rounded), findsOneWidget);

    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, isNull);

    // Can set and clear photo via store
    store.updateCurrentUserPhoto('https://example.com/custom.png');
    await tester.pumpAndSettle();
    expect(store.currentUser?.foto, equals('https://example.com/custom.png'));

    store.updateCurrentUserPhoto(null);
    await tester.pumpAndSettle();
    expect(store.currentUser?.foto, isNull);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
  });

  testWidgets('Registered account can logout and re-login with email, username, phone, or full name', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final store = TripRentStore.instance;
    store.logout();

    // Register via UI with Nama Lengkap "kelompok6" and blank optional username
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan nama lengkap Anda'), 'kelompok6');
    await tester.enterText(find.widgetWithText(TextFormField, 'nama@domain.com'), 'kelompok6.dev@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '0812-xxxx-xxxx'), '081266667777');
    await tester.enterText(find.widgetWithText(TextFormField, 'Minimal 6 karakter'), 'pass1234');
    await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi kata sandi di atas'), 'pass1234');

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Redirects to LoginScreen with email pre-filled -> initial login succeeds
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'pass1234');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(UserDashboard), findsOneWidget);

    // Logout and re-login via fresh LoginScreen using "kelompok6" (Nama Lengkap)
    store.logout();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'email@domain.com, username, atau 08xx'), 'kelompok6');
    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'pass1234');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(UserDashboard), findsOneWidget);
    expect(store.currentUser?.email, equals('kelompok6.dev@example.com'));

    // Also verify re-login by auto-generated username and phone number
    store.logout();
    expect(store.login(identifier: 'kelompok6.dev', password: 'pass1234').success, isTrue);
    store.logout();
    expect(store.login(identifier: '081266667777', password: 'pass1234').success, isTrue);
  });
}
