import 'package:flutter/material.dart';
import '../data/mock_database.dart';
import '../theme/app_theme.dart';
import '../widgets/whatsapp_helper.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'admin_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Konfirmasi Keluar',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun TripRent?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              TripRentStore.instance.logout();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Anda telah berhasil keluar dari akun.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final profile = TripRentStore.instance.companyProfile;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.cardBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              profile.namaWebsite,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              profile.metaDeskripsi,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppTheme.cardBorder),
            const SizedBox(height: 10),
            _infoRow(Icons.location_on_outlined, 'Alamat Kantor', profile.alamat),
            const SizedBox(height: 10),
            _infoRow(
              Icons.phone_outlined,
              'Call Center / WhatsApp',
              profile.noTelp,
              onTap: () => WhatsAppHelper.contactCS(),
            ),
            const SizedBox(height: 10),
            _infoRow(Icons.email_outlined, 'Email Resmi', profile.email),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showPaymentMethodsSheet(BuildContext context) {
    final banks = TripRentStore.instance.companyProfile.bankAccounts;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.cardBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Metode Pembayaran Resmi',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            ...banks.map((b) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.account_balance, color: AppTheme.primaryLight, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.namaBank,
                                style: const TextStyle(
                                    color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(b.noRekening,
                                style: const TextStyle(
                                    color: AppTheme.primaryLight, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('a/n ${b.pemilik}',
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, color: AppTheme.textSecondary, size: 18),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Nomor rekening ${b.noRekening} berhasil disalin!')),
                          );
                        },
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        if (!isFirst)
          const Divider(height: 1, indent: 56, color: AppTheme.cardBorder),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: isFirst ? const Radius.circular(20) : Radius.zero,
            bottom: isLast ? const Radius.circular(20) : Radius.zero,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: (iconColor ?? AppTheme.primaryLight).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor ?? AppTheme.primaryLight, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: textColor ?? AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5),
                        ),
                      ],
                    ],
                  ),
                ),
                trailing ?? const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statBadge(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripRentStore.instance,
      builder: (context, _) {
        final currentUser = TripRentStore.instance.currentUser;
        final isLoggedIn = TripRentStore.instance.isLoggedIn && currentUser != null;
        final userPhoto = currentUser?.foto;
        final bool hasPhoto = isLoggedIn && userPhoto != null && userPhoto.isNotEmpty;
        final orders = TripRentStore.instance.userOrders;
        final completedOrders = orders.where((o) => o.status.toLowerCase() == 'selesai').length;

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                // ── NAVY GRADIENT HERO HEADER ──────────────────────────────
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        // Top bar: title + settings
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Profil Saya',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.settings_outlined, color: Colors.white70, size: 22),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Pengaturan aplikasi')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Avatar + Name + Role
                        Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 3),
                                  ),
                                  child: CircleAvatar(
                                    radius: 46,
                                    backgroundColor: const Color(0xFF1E3A5F),
                                    backgroundImage: hasPhoto ? NetworkImage(userPhoto) : null,
                                    child: !hasPhoto
                                        ? const Icon(Icons.person_rounded, size: 50, color: Colors.white54)
                                        : null,
                                  ),
                                ),
                                if (isLoggedIn)
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentOrange,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(Icons.edit, color: Colors.white, size: 12),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              isLoggedIn ? currentUser.namaLengkap : 'Tamu (Belum Masuk)',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLoggedIn ? currentUser.email : 'Masuk untuk mengelola akun Anda',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 13,
                              ),
                            ),
                            if (isLoggedIn) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_rounded, color: Colors.white70, size: 14),
                                    const SizedBox(width: 6),
                                    Text(
                                      currentUser.level,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Stats bar (only logged in)
                        if (isLoggedIn) ...[
                          Container(
                            margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: Row(
                              children: [
                                _statBadge('Total Pesanan', '${orders.length}'),
                                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                                _statBadge('Selesai', '$completedOrders'),
                                Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.15)),
                                _statBadge('Member Sejak', '2026'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ] else ...[
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                ),

                // White bottom-wave spacer
                Container(
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    children: [
                      // ── GUEST LOGIN BUTTONS ────────────────────────────
                      if (!isLoggedIn) ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                  );
                                },
                                icon: const Icon(Icons.login_rounded, size: 16),
                                label: const Text('Masuk', style: TextStyle(fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  elevation: 0,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                  );
                                },
                                icon: const Icon(Icons.person_add_outlined, size: 16),
                                label: const Text('Daftar', style: TextStyle(fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primary,
                                  side: const BorderSide(color: AppTheme.cardBorder),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── MENU CARD ──────────────────────────────────────
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.cardBorder),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            children: [
                              // Pesanan Saya — tampil untuk user dan admin
                              if ((currentUser?.role ?? 'user') != 'driver')
                                _menuItem(
                                  icon: Icons.receipt_long_outlined,
                                  title: 'Pesanan Saya',
                                  subtitle: 'Riwayat & status pemesanan mobil/tiket',
                                  isFirst: true,
                                  isLast: false,
                                  onTap: () {
                                    if (widget.onNavigateTab != null) {
                                      widget.onNavigateTab!(2);
                                    } else {
                                      Navigator.pushNamed(context, '/orders');
                                    }
                                  },
                                ),

                              // ============================================
                              // DYNAMIC MENU BERDASARKAN ROLE
                              // ============================================
                              ...() {
                                final role = currentUser?.role ?? 'user';

                                // ---- ROLE: ADMIN ----
                                if (role == 'admin') {
                                  return <Widget>[
                                    _menuItem(
                                      icon: Icons.admin_panel_settings_rounded,
                                      title: 'Panel Admin TripRent',
                                      subtitle: 'Kelola armada, sopir, user, pesanan & laporan',
                                      iconColor: AppTheme.success,
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.success.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: AppTheme.success),
                                        ),
                                        child: const Text(
                                          'ADMIN',
                                          style: TextStyle(
                                              color: AppTheme.success, fontSize: 9.5, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const AdminScreen()),
                                      ),
                                    ),
                                    _menuItem(
                                      icon: Icons.people_alt_rounded,
                                      title: 'Kelola Akun Pengguna',
                                      subtitle: 'Lihat, edit, nonaktifkan akun user',
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const AdminScreen()),
                                      ),
                                    ),
                                    _menuItem(
                                      icon: Icons.verified_rounded,
                                      title: 'Verifikasi Transaksi Pembayaran',
                                      subtitle: 'Konfirmasi & validasi pembayaran masuk',
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const AdminScreen()),
                                      ),
                                    ),
                                    _menuItem(
                                      icon: Icons.analytics_rounded,
                                      title: 'Laporan Penjualan',
                                      subtitle: 'Statistik pendapatan & performa armada',
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const AdminScreen()),
                                      ),
                                    ),
                                    _menuItem(
                                      icon: Icons.account_balance_rounded,
                                      title: 'Rekening Resmi Perusahaan',
                                      subtitle: 'Nomor rekening bank TripRent',
                                      onTap: () => _showPaymentMethodsSheet(context),
                                    ),
                                    _menuItem(
                                      icon: Icons.help_outline_rounded,
                                      title: 'Bantuan & FAQ',
                                      subtitle: 'Hubungi WhatsApp Call Center 24/7',
                                      onTap: () => WhatsAppHelper.contactCS(),
                                    ),
                                    _menuItem(
                                      icon: Icons.info_outline_rounded,
                                      title: 'Tentang TripRent',
                                      subtitle: 'Profil perusahaan & ketentuan sewa',
                                      isLast: !isLoggedIn,
                                      onTap: () => _showAboutDialog(context),
                                    ),
                                  ];
                                }

                                // ---- ROLE: DRIVER / SUPIR ----
                                if (role == 'driver') {
                                  return <Widget>[
                                    _menuItem(
                                      icon: Icons.toggle_on_rounded,
                                      title: 'Status Ketersediaan Supir',
                                      subtitle: 'Aktifkan atau nonaktifkan status siap tugas',
                                      iconColor: AppTheme.success,
                                      isFirst: true,
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppTheme.success.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppTheme.success),
                                        ),
                                        child: const Text('TERSEDIA',
                                            style: TextStyle(
                                                color: AppTheme.success, fontSize: 9.5, fontWeight: FontWeight.bold)),
                                      ),
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor: AppTheme.cardColor,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: const Text('Status Ketersediaan',
                                                style:
                                                    TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                            content: const Text(
                                                'Ubah status ketersediaan Anda sebagai supir aktif?',
                                                style: TextStyle(color: AppTheme.textSecondary)),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx),
                                                child: const Text('Tidak Tersedia',
                                                    style: TextStyle(color: AppTheme.error)),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  Navigator.pop(ctx);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(
                                                        content: Text('Status diperbarui: Tersedia untuk tugas.')),
                                                  );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppTheme.success,
                                                  foregroundColor: Colors.white,
                                                ),
                                                child: const Text('Tersedia'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    _menuItem(
                                      icon: Icons.assignment_turned_in_rounded,
                                      title: 'Tugas Perjalanan Saya',
                                      subtitle: 'Daftar pesanan yang ditugaskan kepada Anda',
                                      iconColor: AppTheme.primaryLight,
                                      trailing: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: AppTheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Text('!',
                                            style: TextStyle(
                                                color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                      onTap: () {
                                        if (widget.onNavigateTab != null) widget.onNavigateTab!(1);
                                      },
                                    ),
                                    _menuItem(
                                      icon: Icons.history_rounded,
                                      title: 'Riwayat Perjalanan Selesai',
                                      subtitle: 'Semua perjalanan yang telah diselesaikan',
                                      onTap: () {
                                        if (widget.onNavigateTab != null) widget.onNavigateTab!(2);
                                      },
                                    ),
                                    _menuItem(
                                      icon: Icons.badge_rounded,
                                      title: 'Lisensi & SIM Driver',
                                      subtitle: 'Nomor SIM dan dokumen pengemudi',
                                      onTap: () {
                                        final driver = TripRentStore.instance.currentDriver;
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor: AppTheme.cardColor,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: const Text('Lisensi & SIM',
                                                style: TextStyle(
                                                    color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                            content: Text(
                                              'Nomor SIM: ${driver?.noSim ?? '-'}\nAtas nama: ${driver?.nama ?? currentUser?.namaLengkap ?? '-'}',
                                              style: const TextStyle(color: AppTheme.textSecondary, height: 1.6),
                                            ),
                                            actions: [
                                              TextButton(
                                                  onPressed: () => Navigator.pop(ctx),
                                                  child: const Text('Tutup')),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    _menuItem(
                                      icon: Icons.menu_book_rounded,
                                      title: 'SOP & Panduan Pengemudi',
                                      subtitle: 'Tata cara operasional supir TripRent',
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor: AppTheme.cardColor,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: const Text('SOP Pengemudi TripRent',
                                                style: TextStyle(
                                                    color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                            content: const SingleChildScrollView(
                                              child: Text(
                                                '1. Pastikan kendaraan bersih sebelum menjemput penumpang.\n'
                                                '2. Konfirmasi pesanan minimal 30 menit sebelum keberangkatan.\n'
                                                '3. Gunakan seragam dan tanda pengenal resmi TripRent.\n'
                                                '4. Patuhi peraturan lalu lintas dan keselamatan berkendara.\n'
                                                '5. Jaga komunikasi sopan dengan pelanggan.\n'
                                                '6. Update status perjalanan secara real-time di aplikasi.\n'
                                                '7. Laporkan kendala segera ke dispatcher TripRent.',
                                                style: TextStyle(
                                                    color: AppTheme.textSecondary, fontSize: 12.5, height: 1.6),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                  onPressed: () => Navigator.pop(ctx),
                                                  child: const Text('Mengerti')),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    _menuItem(
                                      icon: Icons.support_agent_rounded,
                                      title: 'Dispatcher / CS TripRent',
                                      subtitle: 'Hubungi dispatcher via WhatsApp',
                                      iconColor: const Color(0xFF25D366),
                                      onTap: () => WhatsAppHelper.contactCS(),
                                    ),
                                    _menuItem(
                                      icon: Icons.info_outline_rounded,
                                      title: 'Tentang TripRent',
                                      subtitle: 'Profil perusahaan & ketentuan sewa',
                                      isLast: !isLoggedIn,
                                      onTap: () => _showAboutDialog(context),
                                    ),
                                  ];
                                }

                                // ---- ROLE: USER (default) ----
                                return <Widget>[
                                  _menuItem(
                                    icon: Icons.favorite_border_rounded,
                                    title: 'Favorit',
                                    subtitle: 'Daftar armada mobil yang disimpan',
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text('Armada favorit tersimpan di akun Anda.')),
                                      );
                                    },
                                  ),
                                  _menuItem(
                                    icon: Icons.payment_rounded,
                                    title: 'Metode Pembayaran',
                                    subtitle: 'Rekening bank resmi & konfirmasi',
                                    onTap: () => _showPaymentMethodsSheet(context),
                                  ),
                                  _menuItem(
                                    icon: Icons.help_outline_rounded,
                                    title: 'Bantuan & FAQ',
                                    subtitle: 'Hubungi WhatsApp Call Center 24/7',
                                    onTap: () => WhatsAppHelper.contactCS(),
                                  ),
                                  _menuItem(
                                    icon: Icons.info_outline_rounded,
                                    title: 'Tentang TripRent',
                                    subtitle: 'Profil perusahaan & ketentuan sewa',
                                    isLast: !isLoggedIn,
                                    onTap: () => _showAboutDialog(context),
                                  ),
                                ];
                              }(),

                              // Logout Row
                              if (isLoggedIn)
                                _menuItem(
                                  icon: Icons.logout_rounded,
                                  title: 'Keluar dari Akun',
                                  iconColor: AppTheme.error,
                                  textColor: AppTheme.error,
                                  isLast: true,
                                  onTap: () => _confirmLogout(context),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── WHATSAPP BUTTON ────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => WhatsAppHelper.contactCS(),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                          label: const Text(
                            'Layanan Pelanggan WhatsApp',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // App version footer
                      Text(
                        'TripRent v1.0.0 • Rental Mobil & Shuttle Travel',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {VoidCallback? onTap}) {
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryLight),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              Text(
                value,
                style: TextStyle(
                  color: onTap != null ? AppTheme.primaryLight : AppTheme.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  decoration: onTap != null ? TextDecoration.underline : null,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null) const Icon(Icons.open_in_new_rounded, size: 14, color: AppTheme.primaryLight),
      ],
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: content),
      );
    }

    return content;
  }
}
