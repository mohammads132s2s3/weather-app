import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../utils/text.dart';
import '../utils/units.dart';
import '../widgets/bento_card.dart';
import '../widgets/metric_card.dart';
import '../widgets/page_body.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_illustration.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenSearch, required this.onOpenForecast});

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenForecast;

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WeatherProvider>();
    final settings = context.watch<SettingsProvider>();
    final p = context.pal;
    final w = wp.weather;

    final List<Widget> content;
    if (wp.status == LoadStatus.error) {
      content = [ErrorStateCard(message: wp.error ?? 'Something went wrong.', onRetry: wp.refresh)];
    } else if (w == null) {
      content = [const DashboardSkeleton()];
    } else {
      content = _content(context, w, settings.units, settings.autoTheme);
    }

    final date = DateFormat('EEEE, MMMM d').format(w?.localNow ?? DateTime.now());
    return PageBody(
      onRefresh: wp.refresh,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14, top: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(date, style: AppText.label(p)),
                Text(w?.city ?? wp.city, style: AppText.title(p), maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            Semantics(
              button: true,
              label: 'Search city',
              child: GestureDetector(
                onTap: onOpenSearch,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: p.card, shape: BoxShape.circle, boxShadow: p.shadow),
                  child: Icon(Icons.search_rounded, size: 20, color: p.accent),
                ),
              ),
            ),
          ]),
        ),
        ...content,
      ],
    );
  }

  List<Widget> _content(BuildContext context, WeatherData w, Units u, bool autoTheme) {
    final p = context.pal;
    final night = !w.isDaytime;
    const gap = SizedBox(height: 10);

    Widget pair(Widget a, Widget b) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: a),
            const SizedBox(width: 10),
            Expanded(child: b),
          ]),
        );

    String feelsCaption() {
      final d = w.feelsLikeC - w.tempC;
      if (d <= -1) return 'Cooler than actual';
      if (d >= 1) return 'Warmer than actual';
      return 'Similar to actual';
    }

    String uvCaption(double v) {
      if (v < 3) return 'Low';
      if (v < 6) return 'Moderate';
      if (v < 8) return 'High';
      if (v < 11) return 'Very high';
      return 'Extreme';
    }

    String visCaption(int m) => m >= 8000 ? 'Clear view' : (m >= 4000 ? 'Moderate' : 'Poor');

    final dew = w.dewPointC;
    final windText = w.windMs == null
        ? '—'
        : '${u.windSpeed(w.windMs!)}${w.windDeg == null ? '' : ' ${Units.compass(w.windDeg!)}'}';
    final heroNote = 'Feels like ${u.degrees(w.feelsLikeC)}.'
        '${w.windMs == null ? '' : ' Wind ${u.windSpeed(w.windMs!)}${w.windDeg == null ? '' : ' ${Units.compass(w.windDeg!)}'}.'}';

    return [
      // Hero
      BentoCard(
        padding: const EdgeInsets.all(20),
        gradient: LinearGradient(begin: const Alignment(-.3, -1), end: const Alignment(.3, 1), colors: [p.heroA, p.heroB]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  u.degrees(w.tempC),
                  style: GoogleFonts.inter(fontSize: 88, fontWeight: FontWeight.w300, letterSpacing: -4.4, height: 1, color: p.text),
                ),
                const SizedBox(height: 6),
                Text(titleCase(w.description), style: AppText.body(p, size: 17, weight: FontWeight.w600)),
              ]),
            ),
            WeatherIllustration(conditionId: w.conditionId, night: night),
          ]),
          const SizedBox(height: 10),
          Text(heroNote, style: AppText.label(p, size: 14)),
          const SizedBox(height: 12),
          Text('H ${u.degrees(w.maxC)}   L ${u.degrees(w.minC)}', style: AppText.body(p, weight: FontWeight.w600)),
        ]),
      ),
      gap,
      // Hourly
      BentoCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Hourly forecast', style: AppText.label(p)),
            GestureDetector(
              onTap: onOpenForecast,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Center(child: Text('7-day ›', style: AppText.body(p, size: 12, weight: FontWeight.w600, color: p.accent))),
              ),
            ),
          ]),
          if (w.hourly.isEmpty)
            Text('Hourly data isn’t provided by the backend yet.', style: AppText.label(p, size: 14))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var i = 0; i < w.hourly.length && i < 24; i++) ...[
                  if (i > 0) const SizedBox(width: 18),
                  _HourItem(
                    label: i == 0 ? 'Now' : DateFormat('h a').format(w.toLocal(w.hourly[i].time)),
                    icon: iconFor(w.hourly[i].conditionId),
                    temp: u.degrees(w.hourly[i].tempC),
                  ),
                ],
              ]),
            ),
        ]),
      ),
      gap,
      pair(
        MetricCard(icon: Icons.thermostat_outlined, label: 'Feels like', value: u.degrees(w.feelsLikeC), caption: feelsCaption()),
        MetricCard(
          icon: Icons.water_drop_outlined,
          label: 'Humidity',
          value: w.humidity == null ? '—' : '${w.humidity}%',
          caption: dew == null ? 'Relative humidity' : 'Dew point ${u.degrees(dew)}',
        ),
      ),
      gap,
      // Wind (wide)
      BentoCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.air, size: 16, color: p.muted),
            const SizedBox(width: 6),
            Text('Wind', style: AppText.label(p)),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(windText, style: AppText.value(p), overflow: TextOverflow.ellipsis)),
            if (w.gustMs != null) Text('Gusts ${u.windSpeed(w.gustMs!)}', style: AppText.label(p)),
          ]),
          const SizedBox(height: 12),
          Container(
            height: 6,
            decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(3)),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: ((w.windMs ?? 0) / 10).clamp(0.0, 1.0),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: LinearGradient(colors: [p.accent, p.accent2]),
                ),
              ),
            ),
          ),
        ]),
      ),
      gap,
      pair(
        MetricCard(
          icon: Icons.wb_sunny_outlined,
          label: 'UV index',
          value: w.uvIndex == null ? '—' : w.uvIndex!.round().toString(),
          caption: w.uvIndex == null ? 'Not provided' : uvCaption(w.uvIndex!),
        ),
        MetricCard(
          icon: Icons.visibility_outlined,
          label: 'Visibility',
          value: w.visibilityM == null ? '—' : u.visibility(w.visibilityM!),
          caption: w.visibilityM == null ? 'Not provided' : visCaption(w.visibilityM!),
        ),
      ),
      gap,
      pair(
        MetricCard(
          icon: Icons.umbrella_outlined,
          label: 'Precipitation',
          value: w.precipChance != null
              ? '${(w.precipChance! * 100).round()}%'
              : (w.rain1h != null ? '${w.rain1h!.toStringAsFixed(1)} mm' : '—'),
          caption: w.precipChance != null ? 'Chance of rain' : (w.rain1h != null ? 'Last hour' : 'Not provided'),
        ),
        MetricCard(
          icon: Icons.speed_rounded,
          label: 'Pressure',
          value: w.pressureHpa == null ? '—' : u.pressureText(w.pressureHpa!),
          caption: 'Atmospheric',
        ),
      ),
      gap,
      _SunCard(w: w, autoTheme: autoTheme),
    ];
  }
}

class _HourItem extends StatelessWidget {
  const _HourItem({required this.label, required this.icon, required this.temp});

  final String label, temp;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44),
      child: Column(children: [
        Text(label, style: AppText.label(p)),
        const SizedBox(height: 8),
        Icon(icon, size: 22, color: p.accent),
        const SizedBox(height: 8),
        Text(temp, style: AppText.body(p, size: 14, weight: FontWeight.w700)),
      ]),
    );
  }
}

class _SunCard extends StatelessWidget {
  const _SunCard({required this.w, required this.autoTheme});

  final WeatherData w;
  final bool autoTheme;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    String fmt(DateTime? t) => t == null ? '—' : DateFormat('h:mm a').format(w.toLocal(t));

    double progress = .5;
    if (w.sunrise != null && w.sunset != null) {
      final total = w.sunset!.difference(w.sunrise!).inSeconds;
      if (total > 0) {
        progress = (DateTime.now().toUtc().difference(w.sunrise!).inSeconds / total).clamp(0.0, 1.0);
      }
    }

    return BentoCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.wb_twilight, size: 16, color: p.muted),
              const SizedBox(width: 6),
              Text('Sunrise', style: AppText.label(p)),
            ]),
            Text(fmt(w.sunrise), style: AppText.value(p)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Sunset', style: AppText.label(p)),
            Text(fmt(w.sunset), style: AppText.value(p)),
          ]),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: CustomPaint(painter: _ArcPainter(progress: progress, track: p.line, show: w.sunrise != null && w.sunset != null)),
        ),
        Text(autoTheme ? 'Theme switches to dark at sunset' : 'Automatic day & night theme is off', style: AppText.label(p)),
      ]),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress, required this.track, required this.show});

  final double progress;
  final Color track;
  final bool show;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 330;
    Offset pt(double x, double y) => Offset(x * sx, y);
    final p0 = pt(5, 48), p1 = pt(165, -40), p2 = pt(325, 48);
    final path = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
    canvas.drawPath(path, Paint()..color = track..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
    if (!show) return;
    final t = progress;
    final x = (1 - t) * (1 - t) * p0.dx + 2 * (1 - t) * t * p1.dx + t * t * p2.dx;
    final y = (1 - t) * (1 - t) * p0.dy + 2 * (1 - t) * t * p1.dy + t * t * p2.dy;
    canvas.drawCircle(Offset(x, y), 6, Paint()..color = const Color(0xFFF7B53D));
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress || old.track != track || old.show != show;
}
