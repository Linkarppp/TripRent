import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shuttle_search_card.dart';

/// ShuttleBookingScreen: Halaman khusus pemesanan tiket shuttle resmi TripRent.
/// Memisahkan form pencarian tiket shuttle dari halaman Beranda agar tampilan
/// beranda tetap bersih, ringkas, dan fokus pada rental kendaraan.
class ShuttleBookingScreen extends StatelessWidget {
  const ShuttleBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Pesan Tiket Shuttle',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Banner Info Resmi
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primaryLight.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Icon(
                      Icons.airport_shuttle_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Shuttle Antar Kota Resmi',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'POOL RESMI',
                                style: TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Pilih jadwal dan nomor kursi sendiri. Tiket instan dengan QR Code Boarding.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Form Pencarian Tiket Shuttle (ShuttleSearchCard)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: ShuttleSearchCard(),
            ),

            const SizedBox(height: 20),

            // 3. Keunggulan Layanan Shuttle TripRent
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.cardBorder),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: AppTheme.primaryLight,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Keunggulan Shuttle TripRent',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildFeatureItem(
                      icon: Icons.storefront_rounded,
                      title: 'Pool Strategis Point-to-Point',
                      desc: 'Titik keberangkatan dan tujuan resmi di pusat kota terdekat dengan ruang tunggu ber-AC.',
                    ),
                    const Divider(color: AppTheme.cardBorder, height: 20),
                    _buildFeatureItem(
                      icon: Icons.schedule_rounded,
                      title: 'Keberangkatan Tepat Waktu',
                      desc: 'Jadwal harian terjadwal teratur tanpa perlu menunggu armada penuh.',
                    ),
                    const Divider(color: AppTheme.cardBorder, height: 20),
                    _buildFeatureItem(
                      icon: Icons.airline_seat_recline_extra_rounded,
                      title: 'Armada Nyaman & Pilih Kursi',
                      desc: 'Fasilitas reclining seat, port charger USB, dan pendingin udara prima.',
                    ),
                    const Divider(color: AppTheme.cardBorder, height: 20),
                    _buildFeatureItem(
                      icon: Icons.qr_code_scanner_rounded,
                      title: 'E-Tiket & Boarding Tanpa Kertas',
                      desc: 'Tunjukkan QR Code E-Tiket dari ponsel Anda saat tiba di pool keberangkatan.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primaryLight, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
