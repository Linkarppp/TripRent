import 'package:flutter/material.dart';
import '../../data/mock_database.dart';
import '../../theme/app_theme.dart';
import '../admin_screen.dart';
import '../login_screen.dart';

/// AdminDashboard: Dashboard utama khusus role Admin TripRent
/// Menggunakan navigasi tab di bagian atas AdminScreen tanpa bottom navigation bar.
class AdminDashboard extends StatefulWidget {
  final bool bypassAuthForTesting;
  final VoidCallback? onLogout;

  const AdminDashboard({
    super.key,
    this.bypassAuthForTesting = false,
    this.onLogout,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Widget _buildUnauthorizedScreen(BuildContext context) {
    final user = TripRentStore.instance.currentUser;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Admin Dashboard TripRent'),
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.error.withValues(alpha: 0.4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.gpp_bad_rounded,
                    color: AppTheme.error,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Akses Dibatasi - Khusus Admin',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  user == null
                      ? 'Silakan masuk menggunakan akun Administrator TripRent untuk mengakses dashboard ini.'
                      : 'Akun Anda (${user.namaLengkap} - ${user.level}) tidak memiliki izin akses Administrator.',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(
                            promptMessage: 'Masuk dengan akun Admin untuk membuka Dashboard Administrator.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Masuk sebagai Admin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripRentStore.instance,
      builder: (context, _) {
        final currentUser = TripRentStore.instance.currentUser;
        final isAuthorized = widget.bypassAuthForTesting ||
            (currentUser != null && currentUser.isAdmin);

        if (!isAuthorized) {
          return _buildUnauthorizedScreen(context);
        }

        return AdminScreen(
          bypassAuthForTesting: widget.bypassAuthForTesting,
        );
      },
    );
  }
}
