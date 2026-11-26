import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_rent/data/mock_database.dart';
import 'package:trip_rent/models/order.dart';
import 'package:trip_rent/screens/orders_screen.dart';
import 'package:trip_rent/screens/admin_screen.dart';
import 'package:trip_rent/widgets/payment_method_selector.dart';
import 'package:trip_rent/widgets/payment_checkout_dialog.dart';
import 'package:trip_rent/widgets/qris_payment_sheet.dart';
import 'package:trip_rent/widgets/shuttle_eticket_card.dart';
import 'package:trip_rent/widgets/ticket_qr_code.dart';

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

  group('1. Fitur Pilihan Metode Pembayaran (PaymentMethodSelector)', () {
    testWidgets('Menampilkan 4 kategori pembayaran utama TripRent dengan radio button card', (tester) async {
      PaymentSelection? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PaymentMethodSelector(
                onSelectionChanged: (sel) => selected = sel,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 4 Kategori harus muncul
      expect(find.text('Transfer Bank'), findsWidgets);
      expect(find.text('E-Wallet'), findsWidgets);
      expect(find.text('Kartu Kredit/Debit'), findsWidgets);
      expect(find.text('QRIS'), findsWidgets);

      // Sub-channel bank harus terlihat secara default (Transfer Bank terpilih)
      expect(find.text('BCA'), findsWidgets);
      expect(find.text('BRI'), findsWidgets);
      expect(find.text('BNI'), findsWidgets);
      expect(find.text('Mandiri'), findsWidgets);

      // Klik E-Wallet
      await tester.tap(find.text('E-Wallet'));
      await tester.pumpAndSettle();

      expect(selected?.category, equals('E-Wallet'));
      expect(find.text('GoPay'), findsWidgets);
      expect(find.text('OVO'), findsWidgets);
      expect(find.text('DANA'), findsWidgets);
      expect(find.text('ShopeePay'), findsWidgets);

      // Pilih DANA
      await tester.tap(find.text('DANA'));
      await tester.pumpAndSettle();
      expect(selected?.channel, equals('DANA'));

      // Klik Kartu Kredit/Debit
      await tester.tap(find.text('Kartu Kredit/Debit'));
      await tester.pumpAndSettle();

      expect(selected?.category, equals('Kartu Kredit/Debit'));
      expect(find.text('Visa'), findsWidgets);
      expect(find.text('Mastercard'), findsWidgets);

      // Klik QRIS
      await tester.tap(find.text('QRIS'));
      await tester.pumpAndSettle();

      expect(selected?.category, equals('QRIS'));
      expect(find.text('QRIS Standar Pembayaran Nasional'), findsWidgets);
    });
  });

  group('2. Fitur E-Tiket Shuttle (ShuttleETicketCard & QR Code)', () {
    testWidgets('E-Tiket menampilkan seluruh komponen yang dipersyaratkan secara lengkap', (tester) async {
      final sampleTicketOrder = RentalOrder(
        id: 99,
        kodeOrders: 'SHU-20261120083015',
        namaPemesan: 'Rahmat Hidayat',
        email: 'user@triprent.com',
        noTelpon: '0812-3456-7890',
        keterangan: 'Shuttle Bandung → Jakarta',
        jemput: 'Outlet Dipatiukur (Bandung)',
        tujuan: 'Outlet Pancoran (Jakarta)',
        status: 'Proses',
        waktu: DateTime.now(),
        car: TripRentStore.instance.cars.first,
        pakaiSopir: true,
        dariTanggal: DateTime(2026, 11, 20),
        sampaiTanggal: DateTime(2026, 11, 20),
        sewaPerhari: 120000,
        totalHari: 1,
        totalHarga: 240000,
        bankPembayaran: 'QRIS (NMID: ID1020038491829)',
        isTicket: true,
        ticketTitle: 'Bandung (Dipatiukur) → Jakarta (Pancoran)',
        paymentStatus: 'Lunas',
        passengerCount: 2,
        seatNumbers: 'Kursi 1A, 2A',
        paymentMethodType: 'QRIS',
        departureTime: '08:00 WIB',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ShuttleETicketCard(order: sampleTicketOrder),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Logo TripRent & Brand
      expect(find.text('TRIPRENT'), findsOneWidget);
      expect(find.text('Shuttle & Travel Pass'), findsOneWidget);

      // 2. Kode Booking
      expect(find.text('KODE BOOKING'), findsOneWidget);
      expect(find.text('SHU-20261120083015'), findsOneWidget);

      // 3. Nama Penumpang
      expect(find.text('Nama Penumpang'), findsOneWidget);
      expect(find.text('Rahmat Hidayat'), findsOneWidget);

      // 4. Rute Keberangkatan & Tujuan
      expect(find.text('Outlet Dipatiukur (Bandung)'), findsOneWidget);
      expect(find.text('Outlet Pancoran (Jakarta)'), findsOneWidget);

      // 5. Tanggal & Jam Keberangkatan
      expect(find.text('08:00 WIB'), findsOneWidget);

      // 6. Jumlah Penumpang
      expect(find.text('2 Penumpang'), findsOneWidget);

      // 7. Nomor Kursi
      expect(find.text('Kursi 1A, 2A'), findsOneWidget);

      // 8. Status Pembayaran LUNAS
      expect(find.text('LUNAS'), findsOneWidget);

      // 9. QR Code Tiket Unik
      expect(find.byType(TicketQrCodeWidget), findsOneWidget);
    });
  });

  group('3. Integrasi Menu Pesanan Saya & Alur Pembayaran', () {
    testWidgets('Pesanan Saya menampilkan tombol Lihat E-Tiket hanya jika pembayaran Lunas', (tester) async {
      // Login sebagai user
      final loginRes = TripRentStore.instance.login(
        identifier: 'user@triprent.com',
        password: 'password123',
      );
      expect(loginRes.success, isTrue);

      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: OrdersScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Tiket yang lunas (id 1: SHU-20261120083015) memiliki tombol 'Lihat E-Tiket'
      expect(find.text('Lihat E-Tiket'), findsWidgets);

      // Tiket yang belum lunas (id 2: SHU-20261121140022) memiliki tombol 'Bayar Sekarang'
      expect(find.text('Bayar Sekarang'), findsWidgets);

      // Klik 'Lihat E-Tiket' membuka BottomSheet E-Tiket
      await tester.tap(find.text('Lihat E-Tiket').first);
      await tester.pumpAndSettle();

      // Verifikasi bottom sheet E-Tiket terbuka
      expect(find.byType(ShuttleETicketSheet), findsOneWidget);
      expect(find.text('E-Tiket Perjalanan Resmi'), findsOneWidget);
      expect(find.text('LUNAS'), findsOneWidget);

      // Tutup sheet
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ShuttleETicketSheet), findsNothing);

      // Klik 'Bayar Sekarang' pada tiket yang belum lunas
      await tester.tap(find.text('Bayar Sekarang').first);
      await tester.pumpAndSettle();

      // Dialog / Sheet checkout pembayaran terbuka
      expect(find.byType(PaymentCheckoutSheet), findsOneWidget);
      expect(find.text('Pilih Metode Pembayaran'), findsWidgets);

      // Konfirmasi Bayar di dalam dialog
      await tester.tap(find.text('Konfirmasi Bayar'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      // Setelah berhasil dikonfirmasi lunas, E-Tiket otomatis tampil
      expect(find.byType(ShuttleETicketSheet), findsOneWidget);
    });
  });

  group('4. Fitur Tampilan QRIS & Simulasi Validasi Pembayaran oleh Admin', () {
    testWidgets('PaymentMethodSelector menampilkan QR Code visual dan info simulasi saat QRIS dipilih', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PaymentMethodSelector(
                onSelectionChanged: (_) {},
                initialSelection: const PaymentSelection(
                  category: 'QRIS',
                  channel: 'QRIS',
                  accountNumber: 'ID1020038491829',
                  accountHolder: 'PT TRIPRENT NUSANTARA',
                  instructions: 'Scan QRIS untuk menyelesaikan pesanan Anda.',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('QRIS Standar Pembayaran Nasional'), findsWidgets);
      expect(find.text('PT TRIPRENT NUSANTARA'), findsWidgets);
      expect(find.text('NMID: ID1020038491829'), findsWidgets);
      expect(find.byType(TicketQrCodeWidget), findsOneWidget);
      expect(find.textContaining('Dapat dipindai dari BCA Mobile'), findsOneWidget);
      expect(find.textContaining('tanpa perlu transfer uang sungguhan'), findsNothing);
    });

    testWidgets('QrisPaymentSheet memunculkan QR Code visual dan tombol validasi admin yang melunasi pesanan', (tester) async {
      final qrisOrder = RentalOrder(
        id: 998,
        kodeOrders: 'SHU-QRIS-998',
        namaPemesan: 'Rudi Tabuti',
        email: 'user@triprent.com',
        noTelpon: '0812-9999-8888',
        keterangan: 'Shuttle Padang → Bukittinggi | Kursi: [2A] | Jam: 09:00 WIB',
        jemput: 'Padang (Pool Tunggul Hitam)',
        tujuan: 'Bukittinggi (Pool Jam Gadang)',
        status: 'Pending',
        waktu: DateTime.now(),
        car: TripRentStore.instance.cars.first,
        pakaiSopir: true,
        dariTanggal: DateTime.now(),
        sampaiTanggal: DateTime.now(),
        sewaPerhari: 120000,
        totalHari: 1,
        totalHarga: 120000,
        bankPembayaran: 'QRIS (NMID: ID1020038491829)',
        isTicket: true,
        ticketTitle: 'Padang → Bukittinggi',
        driverTaskStatus: 'Menunggu Konfirmasi',
        paymentStatus: 'Menunggu Verifikasi',
        passengerCount: 1,
        seatNumbers: 'Kursi 2A',
        paymentMethodType: 'QRIS',
        departureTime: '09:00 WIB',
      );

      TripRentStore.instance.addOrder(qrisOrder);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QrisPaymentSheet(order: qrisOrder),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verifikasi Tampilan QR Code dan Detail Merchant
      expect(find.text('PT TRIPRENT NUSANTARA'), findsOneWidget);
      expect(find.text('NMID: ID1020038491829'), findsOneWidget);
      expect(find.byType(TicketQrCodeWidget), findsOneWidget);
      expect(find.text('Simulasi Pembayaran QRIS'), findsOneWidget);
      expect(find.text('Validasi Pembayaran oleh Admin (Sukses)'), findsOneWidget);

      // Klik tombol validasi admin
      await tester.tap(find.text('Validasi Pembayaran oleh Admin (Sukses)'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      // Periksa status pembayaran di database berubah menjadi Lunas
      final updated = TripRentStore.instance.orders.firstWhere((o) => o.kodeOrders == 'SHU-QRIS-998');
      expect(updated.paymentStatus, equals('Lunas'));
    });

    testWidgets('AdminScreen memungkinkan admin memvalidasi pesanan yang belum lunas secara langsung', (tester) async {
      final loginRes = TripRentStore.instance.login(
        identifier: 'admin@triprent.com',
        password: 'admin123',
      );
      expect(loginRes.success, isTrue);

      final pendingOrder = RentalOrder(
        id: 999,
        kodeOrders: 'TRX-ADMIN-VAL-999',
        namaPemesan: 'Customer Test',
        email: 'customer@test.com',
        noTelpon: '0812-1111-2222',
        keterangan: 'Sewa Avanza Lepas Kunci',
        jemput: 'Kantor TripRent',
        tujuan: 'Kota Padang',
        status: 'Pending',
        waktu: DateTime.now(),
        car: TripRentStore.instance.cars.first,
        pakaiSopir: false,
        dariTanggal: DateTime.now(),
        sampaiTanggal: DateTime.now().add(const Duration(days: 1)),
        sewaPerhari: 350000,
        totalHari: 1,
        totalHarga: 350000,
        bankPembayaran: 'QRIS',
        isTicket: false,
        paymentStatus: 'Menunggu Verifikasi',
        paymentMethodType: 'QRIS',
      );

      TripRentStore.instance.addOrder(pendingOrder);

      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: AdminScreen(initialTabIndex: 4),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol Validasi Lunas (Admin) harus tersedia untuk pesanan yang belum lunas
      expect(find.text('Validasi Lunas (Admin)'), findsWidgets);

      // Tekan tombol validasi admin
      await tester.tap(find.text('Validasi Lunas (Admin)').first);
      await tester.pumpAndSettle();

      // Status pesanan berubah menjadi Lunas
      final verified = TripRentStore.instance.orders.firstWhere((o) => o.kodeOrders == 'TRX-ADMIN-VAL-999');
      expect(verified.paymentStatus, equals('Lunas'));
    });
  });
}
