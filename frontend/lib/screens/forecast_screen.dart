import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../utils/units.dart';
import '../widgets/bento_card.dart';
import '../widgets/page_body.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_illustration.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final w = context.watch<WeatherProvider>().weather;
    final u = context.watch<SettingsProvider>().units;
    final days = w?.daily ?? const <DailyForecast>[];

    return PageBody(children: [
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 14),
        child: Row(children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: p.card, shape: BoxShape.circle, boxShadow: p.shadow),
                child: Icon(Icons.arrow_back_rounded, size: 20, color: p.accent),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text('7-Day Forecast', style: AppText.title(p, size: 22)),
        ]),
      ),
      if (w == null || days.isEmpty)
        const EmptyStateCard(
          icon: Icons.calendar_month_outlined,
          title: 'No daily forecast yet',
          message: 'Your backend currently returns current conditions only, so there is nothing to chart.',
        )
      else ...[
        BentoCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Temperature & precipitation', style: AppText.label(p)),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              width: double.infinity,
              child: CustomPaint(painter: _TrendPainter(days: days, line: p.accent, bar: p.accent2)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < days.length && i < 7; i++)
              _DayRow(
                day: i == 0 ? 'Today' : DateFormat('EEE').format(w.toLocal(days[i].time)),
                d: days[i],
                lo: days.map((d) => d.minC).reduce(math.min),
                hi: days.map((d) => d.maxC).reduce(math.max),
                last: i == days.length - 1 || i == 6,
                u: u,
              ),
          ]),
        ),
      ],
    ]);
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.d, required this.lo, required this.hi, required this.last, required this.u});

  final String day;
  final DailyForecast d;
  final double lo, hi;
  final bool last;
  final Units u;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final range = math.max(hi - lo, 1);
    final left = (d.minC - lo) / range * 90;
    final width = math.max((d.maxC - d.minC) / range * 90, 6.0);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: last ? null : BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        SizedBox(width: 44, child: Text(day, style: AppText.body(p, weight: FontWeight.w700))),
        const SizedBox(width: 8),
        Icon(iconFor(d.conditionId), size: 22, color: p.accent),
        const SizedBox(width: 8),
        SizedBox(width: 34, child: Text(d.pop == null ? '' : '${(d.pop! * 100).round()}%', style: AppText.label(p))),
        SizedBox(width: 34, child: Text(u.degrees(d.minC), style: AppText.label(p))),
        SizedBox(
          width: 90,
          height: 6,
          child: Stack(children: [
            Container(decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(3))),
            Positioned(
              left: left,
              width: width,
              top: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: LinearGradient(colors: [p.accent, p.accent2]),
                ),
              ),
            ),
          ]),
        ),
        const Spacer(),
        Text(u.degrees(d.maxC), style: AppText.body(p, weight: FontWeight.w700)),
      ]),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.days, required this.line, required this.bar});

  final List<DailyForecast> days;
  final Color line, bar;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.length < 2) return;
    final highs = days.map((d) => d.maxC);
    final minV = highs.reduce(math.min), maxV = highs.reduce(math.max);
    final range = math.max(maxV - minV, 1);
    double x(int i) => 20 + i * (size.width - 40) / (days.length - 1);
    double y(double v) => 10 + (1 - (v - minV) / range) * (size.height - 50);

    final barPaint = Paint()..color = bar.withAlpha(90);
    for (var i = 0; i < days.length; i++) {
      final pop = days[i].pop;
      if (pop == null) continue;
      final h = math.max(pop * 30, 3.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x(i) - 6, size.height - 2 - h, 12, h), const Radius.circular(3)),
        barPaint,
      );
    }
    final path = Path()..moveTo(x(0), y(days[0].maxC));
    for (var i = 1; i < days.length; i++) {
      path.lineTo(x(i), y(days[i].maxC));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.days != days || old.line != line || old.bar != bar;
}
