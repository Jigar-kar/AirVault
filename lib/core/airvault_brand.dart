import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_theme.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.inverse = false});
  final bool inverse;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size.square(28),
        painter: _Rotor(mark: true, inverse: inverse),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          'AirVault',
          style: TextStyle(
            color: inverse ? Colors.white : AppTheme.ink,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            letterSpacing: -.6,
          ),
        ),
      ),
    ],
  );
}

class FanPanel extends StatelessWidget {
  const FanPanel(this.title, {super.key, this.tall = false});
  final String title;
  final bool tall;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final diameter = tall ? width * .76 : math.min(width * .56, 240.0);
      final small =
          width < 300 || MediaQuery.textScalerOf(context).scale(16) > 21;
      return SizedBox(
        width: width,
        child: ColoredBox(
          color: AppTheme.steel,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned(
                right: tall ? 12 : -diameter * .16,
                bottom: tall ? -24 : null,
                child: Opacity(
                  opacity: small ? 0.18 : 1.0,
                  child: CustomPaint(
                    size: Size.square(diameter),
                    painter: const _Rotor(),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  tall ? 40 : 28,
                  small || tall ? 24 : diameter * .84,
                  tall ? diameter + 8 : 28,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 32, height: 4, color: AppTheme.signal),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall!
                          .copyWith(
                            color: Colors.white,
                            fontSize: tall
                                ? 36
                                : width < 340
                                ? 26
                                : 30,
                          ),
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

// Drawn in a 200-unit coordinate system so the hub and blade paths share a centre.
class _Rotor extends CustomPainter {
  const _Rotor({this.mark = false, this.inverse = true});
  final bool mark;
  final bool inverse;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 200);
    final ink = Paint()..isAntiAlias = true;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    const edge = Color(0xFFC1BEF7);
    const guide = Color(0xFF68649F);
    void circle(double radius, Color color) =>
        canvas.drawCircle(Offset.zero, radius, pen..color = color);
    void line(double x, double y, double u, double v, Color color) =>
        canvas.drawLine(Offset(x, y), Offset(u, v), pen..color = color);
    if (mark) {
      final blade = Path()
        ..moveTo(2, -14)
        ..cubicTo(-24, -60, 1, -110, 56, -88)
        ..quadraticBezierTo(88, -76, 91, -45)
        ..quadraticBezierTo(41, -52, 14, 0)
        ..close();
      ink.color = inverse ? AppTheme.signal : AppTheme.indigo;
      for (var i = 0; i < 3; i++) {
        canvas.drawPath(blade, ink);
        canvas.rotate(2 * math.pi / 3);
      }
      canvas.drawCircle(Offset.zero, 12, ink);
      return;
    }
    circle(97, guide);
    circle(87, edge);
    circle(83, guide);
    circle(76, guide);
    for (var i = 0; i < 72; i++) {
      line(91, 0, i % 9 == 0 ? 102 : 94, 0, i % 9 == 0 ? edge : guide);
      canvas.rotate(math.pi / 36);
    }
    final blade = Path()
      ..moveTo(-9, -20)
      ..cubicTo(-24, -49, -13, -74, 6, -79)
      ..quadraticBezierTo(30, -79, 47, -62)
      ..cubicTo(19, -60, 20, -33, 7, -20)
      ..close();
    for (var i = 0; i < 7; i++) {
      final accent = i == 6;
      final stroke = accent ? AppTheme.signal : edge;
      canvas.drawPath(
        blade,
        ink..color = accent ? const Color(0xFF766ADC) : const Color(0xFF413E77),
      );
      canvas.drawPath(blade, pen..color = stroke);
      for (var j = 1; j <= 5; j++) {
        final t = j / 6;
        final curve = Path()
          ..moveTo(-9 + 16 * t, -21)
          ..cubicTo(
            -24 + 44 * t,
            -49 + 16 * t,
            -13 + 32 * t,
            -74 + 14 * t,
            6 + 41 * t,
            -79 + 17 * t * t,
          );
        canvas.drawPath(
          curve,
          pen
            ..color = stroke.withValues(alpha: .38)
            ..strokeWidth = .6,
        );
      }
      pen.strokeWidth = .9;
      canvas.rotate(2 * math.pi / 7);
    }
    canvas.drawCircle(Offset.zero, 22, ink..color = AppTheme.steel);
    circle(22, edge);
    circle(19, guide);
    circle(10, edge);
    circle(6, AppTheme.signal);
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(const Offset(15, 0), 1.4, ink..color = edge);
      canvas.rotate(math.pi / 3);
    }
    line(-4, 0, 4, 0, edge);
    line(0, -4, 0, 4, edge);
  }

  @override
  bool shouldRepaint(_Rotor old) => old.mark != mark || old.inverse != inverse;
}
