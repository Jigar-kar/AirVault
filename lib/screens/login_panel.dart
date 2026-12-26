import 'package:flutter/material.dart';

import '../core/app_theme.dart';

const _indigo = AppTheme.indigo;
const _ink = Color(0xFF302F3A);

class LoginPanel extends StatelessWidget {
  const LoginPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.symbol,
    required this.form,
  });
  final Widget form;
  final String title, subtitle;
  final IconData? symbol;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = media.size.width >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: wide ? 48 : 20,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 468),
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE5E5EF)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120E0B36),
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _indigo,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: CustomPaint(painter: _MiniRotor()),
                      ),
                      const SizedBox(width: 12),
                      const Flexible(
                        child: Text(
                          'AirVault',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF686677),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  form,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRotor extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.translate(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      final path = Path()
        ..moveTo(1, -3)
        ..cubicTo(-8, -14, 1, -19, 10, -15)
        ..quadraticBezierTo(14, -10, 5, 0)
        ..close();
      canvas.drawPath(path, p);
      canvas.rotate(2 * 3.14159 / 3);
    }
    canvas.drawCircle(Offset.zero, 4, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Geometric doorway and figure drawn in a fixed view box.
// Kept as a reusable illustration for future onboarding surfaces.
// ignore: unused_element
class _Doorway extends CustomPainter {
  const _Doorway();
  @override
  void paint(Canvas c, Size size) {
    const light = Color(0xFFF1F1F4),
        grey = Color(0xFFCECED4),
        navy = Color(0xFF303047),
        skin = Color(0xFFF7ABAC);
    final fill = Paint();
    void shape(Path path, Color color) => c.drawPath(path, fill..color = color);
    void circle(double x, double y, double radius, Color color) =>
        c.drawCircle(Offset(x, y), radius, fill..color = color);
    void line(
      double x,
      double y,
      double u,
      double v,
      Color color, [
      double width = 1,
    ]) => c.drawLine(
      Offset(x, y),
      Offset(u, v),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    void box(double x, double y, double w, double h, double r, Color color) =>
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(r),
          ),
          fill..color = color,
        );
    void star(double x, double y, double radius, Color color) {
      c.save();
      c.translate(x, y);
      c.scale(radius);
      shape(
        Path()
          ..moveTo(0, -1)
          ..quadraticBezierTo(.12, -.12, 1, 0)
          ..quadraticBezierTo(.12, .12, 0, 1)
          ..quadraticBezierTo(-.12, .12, -1, 0)
          ..quadraticBezierTo(-.12, -.12, 0, -1),
        color,
      );
      c.restore();
    }

    star(64, 31, 10, _indigo);
    star(246, 94, 12, _indigo);
    star(284, 207, 8, grey);
    star(220, 17, 6, grey);
    circle(288, 51, 5, _indigo);
    circle(29, 112, 6, _indigo);
    circle(29, 112, 4, Colors.white);
    shape(
      Path()
        ..moveTo(94, 196)
        ..cubicTo(14, 183, 36, 101, 73, 136)
        ..quadraticBezierTo(93, 152, 94, 196),
      light,
    );
    shape(
      Path()
        ..moveTo(225, 196)
        ..cubicTo(238, 128, 320, 159, 240, 196),
      light,
    );
    line(51, 135, 93, 196, Colors.white, 2);
    line(267, 158, 227, 196, Colors.white, 2);
    box(117, 69, 90, 127, 45, light);
    box(121, 116, 86, 80, 0, light);
    shape(
      Path()
        ..moveTo(87, 196)
        ..lineTo(87, 114)
        ..arcToPoint(const Offset(177, 114), radius: const Radius.circular(45))
        ..lineTo(177, 196)
        ..close(),
      grey,
    );
    box(109, 99, 45, 69, 3, Colors.white);
    line(131.5, 99, 131.5, 168, light, 2);
    for (final y in [122.0, 145.0]) {
      line(109, y, 154, y, light, 2);
    }
    circle(167, 149, 5, _indigo);
    // Shoes, trousers, arms, shirt and head.
    line(191, 184, 190, 193, skin, 5);
    line(212, 184, 213, 193, skin, 5);
    box(181, 192, 13, 4, 2, navy);
    box(205, 192, 12, 4, 2, navy);
    shape(
      Path()
        ..moveTo(187, 144)
        ..lineTo(210, 144)
        ..lineTo(216, 189)
        ..lineTo(209, 189)
        ..lineTo(199, 157)
        ..lineTo(194, 189)
        ..lineTo(187, 189)
        ..close(),
      navy,
    );
    line(185, 128, 181, 141, skin, 5);
    line(181, 141, 171, 147, skin, 5);
    circle(171, 147, 3, skin);
    line(212, 126, 215, 151, skin, 5);
    circle(215, 152, 3, skin);
    box(193, 106, 8, 11, 1, skin);
    shape(
      Path()
        ..moveTo(183, 117)
        ..quadraticBezierTo(197, 106, 211, 118)
        ..lineTo(216, 132)
        ..lineTo(209, 134)
        ..lineTo(211, 146)
        ..lineTo(187, 146)
        ..lineTo(188, 132)
        ..lineTo(179, 130)
        ..close(),
      _indigo,
    );
    circle(194, 101, 9, skin);
    shape(
      Path()
        ..moveTo(184, 98)
        ..cubicTo(181, 87, 202, 87, 204, 98)
        ..quadraticBezierTo(205, 107, 198, 108)
        ..lineTo(196, 101)
        ..lineTo(192, 101)
        ..lineTo(191, 98)
        ..close(),
      navy,
    );
    circle(197, 101, 2, skin);
    line(48, 196, 276, 196, navy, 1.25);
  }

  @override
  bool shouldRepaint(_Doorway oldDelegate) => false;
}
