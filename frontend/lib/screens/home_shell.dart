import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../widgets/nav_bar.dart';
import 'dashboard_screen.dart';
import 'forecast_screen.dart';
import 'locations_screen.dart';
import 'maps_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

/// Hosts the four tabs and the floating bottom navigation.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  bool _forecast = false;

  Future<void> _openSearch({bool saveOnSelect = false}) async {
    final picked = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(saveOnSelect: saveOnSelect),
      ),
    );

    if (picked == true && mounted) {
      setState(() {
        _tab = 0;
        _forecast = false;
      });
    }
  }

  void _showWeather() => setState(() {
    _tab = 0;
    _forecast = false;
  });

  Widget _page() {
    switch (_tab) {
      case 1:
        return const MapsScreen();

      case 2:
        return LocationsScreen(
          onOpenSearch: () => _openSearch(saveOnSelect: true),
          onOpenWeather: _showWeather,
        );

      case 3:
        return const SettingsScreen();

      default:
        return _forecast
            ? ForecastScreen(onBack: () => setState(() => _forecast = false))
            : DashboardScreen(
                onOpenSearch: _openSearch,
                onOpenForecast: () => setState(() => _forecast = true),
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bottom = MediaQuery.of(context).padding.bottom;

    return PopScope(
      canPop: !_forecast,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() => _forecast = false);
        }
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey('$_tab-$_forecast'),
                  child: _page(),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 18 + bottom,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: AriaNavBar(
                    index: _tab,
                    onChanged: (i) => setState(() {
                      _tab = i;
                      _forecast = false;
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
