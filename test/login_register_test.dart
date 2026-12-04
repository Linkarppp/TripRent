import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_rent/data/mock_database.dart';
import 'package:trip_rent/main.dart';
import 'package:trip_rent/models/order.dart';
import 'package:trip_rent/screens/admin/admin_dashboard.dart';
import 'package:trip_rent/screens/driver/driver_dashboard.dart';
import 'package:trip_rent/screens/login_screen.dart';
import 'package:trip_rent/screens/orders_screen.dart';
import 'package:trip_rent/screens/register_screen.dart';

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

  testWidgets('User can register own Driver & Admin accounts via UI and login via LoginScreen', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Register self-made Driver through RegisterScreen UI
    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daftar Sebagai'), findsOneWidget);
    expect(find.text('Pelanggan'), findsOneWidget);
    expect(find.text('Supir'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    await tester.tap(find.text('Supir'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan nama lengkap Anda'), 'Surya Mandiri');
    await tester.enterText(find.widgetWithText(TextFormField, 'contoh: budi_santoso'), 'surya_supir');
    await tester.enterText(find.widgetWithText(TextFormField, 'nama@domain.com'), 'surya.supir@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '0812-xxxx-xxxx'), '081277776666');
    await tester.enterText(find.widgetWithText(TextFormField, 'Misal: SIM A & B1 Umum'), 'SIM B1 12345');
    await tester.enterText(find.widgetWithText(TextFormField, 'Minimal 6 karakter'), 'rahasia123');
    await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi kata sandi di atas'), 'rahasia123');

    await tester.ensureVisible(find.text('Daftar & Masuk'));
    await tester.tap(find.text('Daftar & Masuk'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(DriverDashboard), findsOneWidget);
    expect(TripRentStore.instance.currentDriver?.nama, equals('Surya Mandiri'));

    // Logout & login again via LoginScreen with custom username
    TripRentStore.instance.logout();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'email@domain.com, username, atau 08xx'), 'surya_supir');
    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan kata sandi'), 'rahasia123');
    await tester.ensureVisible(find.text('Masuk Sekarang'));
    await tester.tap(find.text('Masuk Sekarang'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(DriverDashboard), findsOneWidget);
    expect(TripRentStore.instance.currentUser?.username, equals('surya_supir'));

    // Register self-made Admin through RegisterScreen UI
    TripRentStore.instance.logout();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Masukkan nama lengkap Anda'), 'Owner Sendiri');
    await tester.enterText(find.widgetWithText(TextFormField, 'contoh: budi_santoso'), 'owner_app');
    await tester.enterText(find.widgetWithText(TextFormField, 'nama@domain.com'), 'owner@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, '0812-xxxx-xxxx'), '081288889999');
    await tester.enterText(find.widgetWithText(TextFormField, 'Minimal 6 karakter'), 'ownerpass123');
    await tester.enterText(find.widgetWithText(TextFormField, 'Ulangi kata sandi di atas'), 'ownerpass123');

    await tester.ensureVisible(find.text('Daftar & Masuk'));
    await tester.tap(find.text('Daftar & Masuk'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboard), findsOneWidget);
    expect(TripRentStore.instance.currentUser?.isAdmin, isTrue);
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
}
