import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../utils/text.dart';
import '../utils/units.dart';
import '../widgets/aria_controls.dart';
import '../widgets/bento_card.dart';
import '../widgets/page_body.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_illustration.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key, required this.onOpenSearch, required this.onOpenWeather});

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenWeather;

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final wp = context.watch<WeatherProvider>();
    final u = context.watch<SettingsProvider>().units;
    final current = wp.weather;
    final others = wp.saved.where((s) => s.toLowerCase() != wp.city.toLowerCase()).toList();

    Future<void> open(String name) async {
      await context.read<WeatherProvider>().load(name);
      widget.onOpenWeather();
    }

    Widget small(String name) {
      final w = wp.savedWeather[name];
      return BentoCard(
        minHeight: 150,
        onTap: _editing ? null : () => open(name),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(w == null ? Icons.cloud_outlined : iconFor(w.conditionId), size: 24, color: p.accent),
            const SizedBox(height: 56),
            Text(w == null ? '—' : u.degrees(w.tempC), style: AppText.value(p)),
            Text(name, style: AppText.body(p, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(w == null ? 'Unavailable' : sentenceCase(w.description), style: AppText.label(p), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
          if (_editing) Positioned(right: 0, top: 0, child: _removeButton(name)),
        ]),
      );
    }

    Widget wide(String name) {
      final w = wp.savedWeather[name];
      return BentoCard(
        onTap: _editing ? null : () => open(name),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: AppText.body(p, weight: FontWeight.w600)),
              Text(
                w == null ? 'Unavailable' : '${sentenceCase(w.description)} · H ${u.degrees(w.maxC)} L ${u.degrees(w.minC)}',
                style: AppText.label(p),
              ),
            ]),
          ),
          Text(w == null ? '—' : u.degrees(w.tempC), style: AppText.value(p)),
          if (_editing) _removeButton(name),
        ]),
      );
    }

    // Bento rhythm from the design: two small tiles, then one wide tile, repeat.
    final rows = <Widget>[];
    var i = 0, phase = 0;
    while (i < others.length) {
      if (phase.isEven) {
        final hasSecond = i + 1 < others.length;
        rows.add(IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: small(others[i])),
            const SizedBox(width: 10),
            Expanded(child: hasSecond ? small(others[i + 1]) : const SizedBox()),
          ]),
        ));
        i += hasSecond ? 2 : 1;
      } else {
        rows.add(wide(others[i]));
        i++;
      }
      rows.add(const SizedBox(height: 10));
      phase++;
    }

    return PageBody(
      onRefresh: wp.refreshSaved,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Locations', style: AppText.title(p)),
            AriaButton(label: _editing ? 'Done' : 'Edit', filled: false, onPressed: () => setState(() => _editing = !_editing)),
          ]),
        ),
        _CurrentCard(city: wp.city, w: current, u: u, onTap: widget.onOpenWeather),
        const SizedBox(height: 10),
        if (others.isEmpty && current != null)
          EmptyStateCard(
            icon: Icons.place_outlined,
            title: 'No saved locations',
            message: 'Search for a city to follow its forecast.',
            actionLabel: 'Add a city',
            onAction: widget.onOpenSearch,
          ),
        ...rows,
        if (others.isNotEmpty || current == null) _AddButton(onTap: widget.onOpenSearch),
      ],
    );
  }

  Widget _removeButton(String name) => IconButton(
        tooltip: 'Remove $name',
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        onPressed: () => context.read<WeatherProvider>().removeSaved(name),
        icon: Icon(Icons.remove_circle_rounded, color: context.pal.accent2),
      );
}

class _CurrentCard extends StatelessWidget {
  const _CurrentCard({required this.city, required this.w, required this.u, required this.onTap});

  final String city;
  final WeatherData? w;
  final Units u;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return BentoCard(
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      gradient: LinearGradient(begin: const Alignment(-.3, -1), end: const Alignment(.3, 1), colors: [p.heroA, p.heroB]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Current city', style: AppText.label(p)),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(w?.city ?? city, style: AppText.title(p, size: 22), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                w == null ? 'Loading…' : '${titleCase(w!.description)} · H ${u.degrees(w!.maxC)} L ${u.degrees(w!.minC)}',
                style: AppText.label(p),
              ),
            ]),
          ),
          Text(
            w == null ? '—' : u.degrees(w!.tempC),
            style: AppText.body(p, size: 56, weight: FontWeight.w300).copyWith(letterSpacing: -2.2, height: 1),
          ),
        ]),
      ]),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: 'Add location',
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(color: p.accent, radius: 24),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: Text('+ Add location', style: AppText.body(p, weight: FontWeight.w600, color: p.accent)),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(1), Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color || old.radius != radius;
}
