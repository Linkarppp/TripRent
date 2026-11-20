import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BrandLogo extends StatelessWidget {
  final double fontSize;
  final bool showTagline;
  final bool isLightOnDark;

  const BrandLogo({
    super.key,
    this.fontSize = 28,
    this.showTagline = false,
    this.isLightOnDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isLightOnDark ? Colors.white : AppTheme.textPrimary;
    final accentColor = AppTheme.accentOrange;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Stylized Clean Aerodynamic Roofline
        CustomPaint(
          size: Size(fontSize * 2.1, fontSize * 0.45),
          painter: _CarRooflinePainter(
            color: isLightOnDark ? Colors.white : AppTheme.primary,
            accentColor: accentColor,
          ),
        ),
        const SizedBox(height: 3),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              fontFamily: 'Montserrat',
            ),
            children: [
              TextSpan(text: 'Trip', style: TextStyle(color: textColor)),
              TextSpan(text: 'Rent', style: TextStyle(color: accentColor)),
            ],
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'Rental Mobil & Shuttle Travel Terpercaya',
            style: TextStyle(
              fontSize: fontSize * 0.38,
              color: isLightOnDark ? Colors.white.withValues(alpha: 0.85) : AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _CarRooflinePainter extends CustomPainter {
  final Color color;
  final Color accentColor;

  _CarRooflinePainter({required this.color, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.28
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.06, size.height * 0.95);
    path.cubicTo(
      size.width * 0.25,
      size.height * 0.12,
      size.width * 0.72,
      size.height * 0.12,
      size.width * 0.94,
      size.height * 0.95,
    );

    canvas.drawPath(path, paint);

    // Subtle Amber/Orange Accent dot
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.95), size.height * 0.18, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _CarRooflinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accentColor != accentColor;
}
