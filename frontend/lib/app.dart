import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class AriaApp extends StatefulWidget {
  const AriaApp({super.key});

  @override
  State<AriaApp> createState() => _AriaAppState();
}

class _AriaAppState extends State<AriaApp> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    // Re-evaluate day/night once a minute so the theme flips at sunrise/sunset.
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auto = context.select<SettingsProvider, bool>((s) => s.autoTheme);
    final weather = context.watch<WeatherProvider>().weather;
    final ThemeMode mode;
    if (!auto) {
      mode = ThemeMode.system;
    } else {
      final day = weather?.isDaytime ?? _fallbackDay();
      mode = day ? ThemeMode.light : ThemeMode.dark;
    }
    return MaterialApp(
      title: 'Aria Weather',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      themeAnimationDuration: const Duration(milliseconds: 600),
      themeAnimationCurve: Curves.easeInOut,
      home: const HomeShell(),
    );
  }

  bool _fallbackDay() {
    final h = DateTime.now().hour;
    return h >= 6 && h < 18;
  }
}
