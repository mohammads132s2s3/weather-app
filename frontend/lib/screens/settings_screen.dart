import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../utils/units.dart';
import '../widgets/aria_controls.dart';
import '../widgets/page_body.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<SettingsProvider>();
    final w = context.watch<WeatherProvider>().weather;

    String time(DateTime? t, String fallback) =>
        t == null || w == null ? fallback : DateFormat('h:mm a').format(w.toLocal(t));
    final schedule = 'Light ${time(w?.sunrise, '6:00 AM')} · Dark ${time(w?.sunset, '6:00 PM')}'
        '${w?.sunrise == null ? ' (default)' : ''}';

    const gap = SizedBox(height: 16);
    return PageBody(children: [
      Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 14),
        child: Text('Settings', style: AppText.title(p)),
      ),
      SettingsGroup(title: 'APPEARANCE', rows: [
        SettingsRow(
          label: 'Automatic day & night',
          trailing: AriaSwitch(value: s.autoTheme, onChanged: s.setAutoTheme, label: 'Automatic theme'),
        ),
        Text(schedule, style: AppText.label(p, size: 13)),
      ]),
      gap,
      SettingsGroup(title: 'UNITS', rows: [
        SettingsRow(
          label: 'Temperature',
          trailing: AriaSegmented<TempUnit>(
            values: TempUnit.values,
            labels: const ['°F', '°C'],
            selected: s.tempUnit,
            onChanged: s.setTempUnit,
          ),
        ),
        SettingsRow(
          label: 'Wind speed',
          trailing: AriaSegmented<WindUnit>(
            values: WindUnit.values,
            labels: const ['mph', 'km/h'],
            selected: s.windUnit,
            onChanged: s.setWindUnit,
          ),
        ),
        SettingsRow(
          label: 'Pressure',
          trailing: AriaSegmented<PressureUnit>(
            values: PressureUnit.values,
            labels: const ['inHg', 'hPa'],
            selected: s.pressureUnit,
            onChanged: s.setPressureUnit,
          ),
        ),
      ]),
      gap,
      SettingsGroup(title: 'NOTIFICATIONS', rows: [
        SettingsRow(
          label: 'Severe weather alerts',
          trailing: AriaSwitch(value: s.severeAlerts, onChanged: s.setSevereAlerts, label: 'Severe alerts'),
        ),
        SettingsRow(
          label: 'Rain starting soon',
          trailing: AriaSwitch(value: s.rainAlerts, onChanged: s.setRainAlerts, label: 'Rain alerts'),
        ),
      ]),
    ]);
  }
}
