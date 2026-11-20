import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Buka WhatsApp dengan nomor HP Indonesia (format: 08xx-xxxx-xxxx atau 08xxxxxxxxx)
Future<void> openWhatsApp(
  BuildContext context,
  String phone, {
  String message = '',
}) async {
  // Bersihkan: hapus tanda -, spasi, titik
  final cleaned = phone.replaceAll(RegExp(r'[-\s\.]'), '');
  // Ubah awalan 0 → 62 (kode Indonesia)
  final intlNumber =
      cleaned.startsWith('0') ? '62${cleaned.substring(1)}' : cleaned;

  final encoded = Uri.encodeComponent(message);
  final uri = Uri.parse(
    message.isNotEmpty
        ? 'https://wa.me/$intlNumber?text=$encoded'
        : 'https://wa.me/$intlNumber',
  );

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp tidak dapat dibuka'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

