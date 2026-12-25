import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

enum Sky { clear, partly, cloudy, rain, snow, storm, fog }

Sky skyFor(int id) {
  if (id >= 200 && id < 300) return Sky.storm;
  if (id >= 300 && id < 600) return Sky.rain;
  if (id >= 600 && id < 700) return Sky.snow;
  if (id >= 700 && id < 800) return Sky.fog;
  if (id == 800) return Sky.clear;
  if (id == 801 || id == 802) return Sky.partly;
  return Sky.cloudy;
}

IconData iconFor(int id, {bool night = false}) {
  switch (skyFor(id)) {
    case Sky.clear:
      return night ? Icons.nightlight_outlined : Icons.wb_sunny_outlined;
    case Sky.partly:
      return Icons.wb_cloudy_outlined;
    case Sky.cloudy:
      return Icons.cloud_outlined;
    case Sky.rain:
      return Icons.grain;
    case Sky.snow:
      return Icons.ac_unit;
    case Sky.storm:
      return Icons.thunderstorm_outlined;
    case Sky.fog:
      return Icons.blur_on;
  }
}

/// Hero illustration (sun / moon + cloud), drawn natively on a 110x90 canvas.
class WeatherIllustration extends StatelessWidget {
  const WeatherIllustration({super.key, required this.conditionId, this.night = false});

  final int conditionId;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      excludeSemantics: true,
      child: CustomPaint(
        size: const Size(110, 90),
        painter: _IllustrationPainter(sky: skyFor(conditionId), night: night, cloud: p.card, stroke: p.line),
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter({required this.sky, required this.night, required this.cloud, required this.stroke});

  final Sky sky;
  final bool night;
  final Color cloud, stroke;

  void _celestial(Canvas c, Offset o, double r) {
    if (night) {
      final moon = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: o, radius: r)),
        Path()..addOval(Rect.fromCircle(center: o + Offset(r * .45, -r * .35), radius: r * .85)),
      );
      c.drawPath(moon, Paint()..color = const Color(0xFFC9D3F5));
    } else {
      c.drawCircle(o, r, Paint()..color = const Color(0xFFF7B53D));
    }
  }

  void _cloud(Canvas c) {
    final path = Path()
      ..moveTo(30, 80)
      ..arcToPoint(const Offset(30, 44), radius: const Radius.circular(18))
      ..arcToPoint(const Offset(72, 40), radius: const Radius.circular(22))
      ..arcToPoint(const Offset(72, 80), radius: const Radius.circular(15))
      ..close();
    c.drawPath(path, Paint()..color = cloud);
    c.drawPath(path, Paint()..color = stroke..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  void _drops(Canvas c, {bool snow = false, bool bolt = false}) {
    final paint = Paint()
      ..color = const Color(0xFF5B8DEF)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final x in [38.0, 52.0, 66.0]) {
      if (snow) {
        c.drawCircle(Offset(x, 76), 2.5, paint);
      } else {
        c.drawLine(Offset(x, 68), Offset(x - 4, 80), paint);
      }
    }
    if (bolt) {
      final b = Path()..moveTo(54, 58)..lineTo(46, 74)..lineTo(54, 74)..lineTo(50, 88)..lineTo(62, 68)..lineTo(54, 68)..close();
      c.drawPath(b, Paint()..color = const Color(0xFFF7B53D));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 110, size.height / 90);
    switch (sky) {
      case Sky.clear:
        _celestial(canvas, const Offset(55, 45), 28);
      case Sky.partly:
        _celestial(canvas, const Offset(38, 34), 22);
        _cloud(canvas);
      case Sky.cloudy:
        canvas.translate(0, -6);
        _cloud(canvas);
      case Sky.rain:
      case Sky.snow:
      case Sky.storm:
        canvas.translate(0, -18);
        _cloud(canvas);
        canvas.translate(0, 8);
        _drops(canvas, snow: sky == Sky.snow, bolt: sky == Sky.storm);
      case Sky.fog:
        canvas.translate(0, -12);
        _cloud(canvas);
        final line = Paint()..color = stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
        for (final y in [86.0, 94.0]) {
          canvas.drawLine(Offset(26, y), Offset(78, y), line);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IllustrationPainter old) =>
      old.sky != sky || old.night != night || old.cloud != cloud || old.stroke != stroke;
}
