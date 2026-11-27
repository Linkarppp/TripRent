import 'package:flutter/material.dart';
import '../data/mock_database.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../widgets/formatters.dart';
import 'shuttle_eticket_card.dart';
import 'ticket_qr_code.dart';

/// Modal dialog helper untuk menampilkan kode QRIS dan alur validasi admin
void showQrisPaymentDialog({
  required BuildContext context,
  required RentalOrder order,
  VoidCallback? onPaymentSuccess,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => QrisPaymentSheet(
      order: order,
      onPaymentSuccess: onPaymentSuccess,
    ),
  );
}

/// QrisPaymentSheet: Tampilan pembayaran QRIS resmi TripRent.
/// Memunculkan QR Code visual berstandar nasional dan mendukung simulasi
/// validasi pembayaran oleh Admin tanpa perlu transfer uang sungguhan.
class QrisPaymentSheet extends StatefulWidget {
  final RentalOrder order;
  final VoidCallback? onPaymentSuccess;

  const QrisPaymentSheet({
    super.key,
    required this.order,
    this.onPaymentSuccess,
  });

  @override
  State<QrisPaymentSheet> createState() => _QrisPaymentSheetState();
}

class _QrisPaymentSheetState extends State<QrisPaymentSheet> {
  bool _isProcessing = false;

  void _handleAdminValidation() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    // Validasi pembayaran pesanan menjadi Lunas di store
    TripRentStore.instance.verifyPayment(widget.order.kodeOrders, 'Lunas');

    // Ambil order yang sudah terupdate
    final updatedOrder = TripRentStore.instance.orders.firstWhere(
      (o) => o.kodeOrders == widget.order.kodeOrders,
      orElse: () => widget.order.copyWith(paymentStatus: 'Lunas'),
    );

    setState(() => _isProcessing = false);
    Navigator.pop(context); // Tutup QRIS sheet

    if (widget.onPaymentSuccess != null) {
      widget.onPaymentSuccess!();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran QRIS berhasil divalidasi oleh Admin! Status: LUNAS.'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Otomatis buka E-Tiket jika tiket shuttle / travel
    if (updatedOrder.isTicket) {
      showShuttleETicketModal(context, updatedOrder);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.cardBorder,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.qr_code_scanner_rounded, color: AppTheme.primaryLight, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Pembayaran QRIS',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                children: [
                  // QRIS Display Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Header Logo QRIS & Merchant Name
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'QRIS',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'GPN / QRIS NASIONAL',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textMuted,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Text(
                                  'NMID: ID1020038491829',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: AppTheme.cardBorder),
                        const SizedBox(height: 12),

                        // Merchant Name
                        const Text(
                          'PT TRIPRENT NUSANTARA',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Official TripRent Merchant Padang & Travel',
                          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 16),

                        // VISUAL QR CODE WIDGET
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.cardBorder, width: 1.5),
                          ),
                          child: TicketQrCodeWidget(
                            data: 'QRIS:TRIPRENT:${widget.order.kodeOrders}:${widget.order.totalHarga}:ID1020038491829',
                            size: 180,
                            foregroundColor: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Total Harga
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.cardBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Tagihan:',
                                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                              Text(
                                Formatters.rupiah(widget.order.totalHarga),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.primaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Supported apps note
                        const Text(
                          'Scan dengan BCA Mobile, Livin\' Mandiri, BRImo, BNI, GoPay, OVO, DANA, ShopeePay atau mobile banking lainnya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.35),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Order Reference Info Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kode Booking: ${widget.order.kodeOrders}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (widget.order.paymentStatus == 'Lunas' ? AppTheme.success : AppTheme.warning)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                widget.order.paymentStatus == 'Lunas' ? 'LUNAS' : 'Menunggu Validasi',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: widget.order.paymentStatus == 'Lunas' ? AppTheme.success : AppTheme.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.order.isTicket
                              ? (widget.order.ticketTitle ?? widget.order.car.nama)
                              : widget.order.car.nama,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Info Simulasi Validasi Admin
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: Color(0xFF0284C7), size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Simulasi Pembayaran QRIS',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0284C7),
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Tidak perlu memindai atau mentransfer uang sungguhan. Cukup klik tombol validasi di bawah untuk mengonfirmasi bahwa pembayaran QRIS telah sukses divalidasi oleh Admin.',
                                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tombol Validasi Admin (Sukses)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _handleAdminValidation,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.verified_user_rounded, size: 20),
                      label: Text(
                        _isProcessing ? 'Memvalidasi...' : 'Validasi Pembayaran oleh Admin (Sukses)',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Tombol Simpan & Validasi Nanti
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textSecondary,
                        side: const BorderSide(color: AppTheme.cardBorder),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text(
                        'Simpan & Validasi Nanti (Lewat Panel Admin)',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
