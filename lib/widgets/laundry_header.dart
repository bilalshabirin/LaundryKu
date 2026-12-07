import 'package:flutter/material.dart';

class LaundryHeader extends StatelessWidget {
  const LaundryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: _BottomCurveClipper(),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(24, topPadding + 28, 24, 46),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E40AF), Color(0xFF2563EB), Color(0xFF3B82F6)],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Aksen gelembung & kilau kebersihan
            Positioned(
              top: -18,
              left: -14,
              child: _BubbleCircle(size: 84, opacity: 0.08),
            ),
            Positioned(
              top: 10,
              right: -20,
              child: _BubbleCircle(size: 110, opacity: 0.07),
            ),
            Positioned(
              bottom: 6,
              left: 28,
              child: _BubbleCircle(size: 36, opacity: 0.10),
            ),
            Positioned(
              top: 14,
              left: 52,
              child: Icon(
                Icons.auto_awesome,
                size: 16,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
            Positioned(
              bottom: 18,
              right: 44,
              child: Icon(
                Icons.auto_awesome,
                size: 20,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),

            // Konten Utama Branding
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Center(child: _HangerShirtLogo()),
                ),
                const SizedBox(height: 14),
                const Text(
                  'LaundryKu',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Bersih, Rapi, Tepat Waktu',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFEFF6FF),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BubbleCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _BubbleCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity + 0.06),
          width: 1.2,
        ),
      ),
    );
  }
}

class _HangerShirtLogo extends StatelessWidget {
  const _HangerShirtLogo();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(44, 44),
      painter: _HangerShirtPainter(),
    );
  }
}

class _HangerShirtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint strokePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint fillPaint = Paint()
      ..color = const Color(0xFFDBEAFE)
      ..style = PaintingStyle.fill;

    // Pengait gantungan baju (Hanger hook)
    final Path hookPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.22)
      ..lineTo(size.width * 0.5, size.height * 0.16)
      ..arcToPoint(
        Offset(size.width * 0.58, size.height * 0.10),
        radius: const Radius.circular(4),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(size.width * 0.44, size.height * 0.10),
        radius: const Radius.circular(4.5),
        clockwise: false,
      );
    canvas.drawPath(hookPath, strokePaint);

    // Bahu gantungan
    final Path hangerShoulder = Path()
      ..moveTo(size.width * 0.22, size.height * 0.32)
      ..lineTo(size.width * 0.50, size.height * 0.21)
      ..lineTo(size.width * 0.78, size.height * 0.32);
    canvas.drawPath(hangerShoulder, strokePaint);

    // Bentuk kemeja rapi di bawah gantungan
    final Path shirtPath = Path()
      ..moveTo(size.width * 0.34, size.height * 0.34)
      ..lineTo(size.width * 0.16, size.height * 0.45)
      ..lineTo(size.width * 0.24, size.height * 0.56)
      ..lineTo(size.width * 0.32, size.height * 0.51)
      ..lineTo(size.width * 0.32, size.height * 0.86)
      ..lineTo(size.width * 0.68, size.height * 0.86)
      ..lineTo(size.width * 0.68, size.height * 0.51)
      ..lineTo(size.width * 0.76, size.height * 0.56)
      ..lineTo(size.width * 0.84, size.height * 0.45)
      ..lineTo(size.width * 0.66, size.height * 0.34)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.42,
        size.width * 0.34,
        size.height * 0.34,
      )
      ..close();

    canvas.drawPath(shirtPath, fillPaint);
    canvas.drawPath(shirtPath, strokePaint);

    // Detail kerah & kancing kemeja
    canvas.drawLine(
      Offset(size.width * 0.50, size.height * 0.41),
      Offset(size.width * 0.50, size.height * 0.76),
      strokePaint..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.lineTo(0, size.height - 28);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 16,
      size.width,
      size.height - 28,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
