import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/units.dart';

class SettingsProvider extends ChangeNotifier {
  TempUnit tempUnit = TempUnit.fahrenheit;
  WindUnit windUnit = WindUnit.mph;
  PressureUnit pressureUnit = PressureUnit.inHg;
  bool autoTheme = true;
  bool severeAlerts = true;
  bool rainAlerts = false;

  Units get units => Units(tempUnit, windUnit, pressureUnit);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    T pick<T>(List<T> values, String key, T fallback) {
      final i = p.getInt(key);
      return i != null && i >= 0 && i < values.length ? values[i] : fallback;
    }

    tempUnit = pick(TempUnit.values, 'tempUnit', tempUnit);
    windUnit = pick(WindUnit.values, 'windUnit', windUnit);
    pressureUnit = pick(PressureUnit.values, 'pressureUnit', pressureUnit);
    autoTheme = p.getBool('autoTheme') ?? autoTheme;
    severeAlerts = p.getBool('severeAlerts') ?? severeAlerts;
    rainAlerts = p.getBool('rainAlerts') ?? rainAlerts;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('tempUnit', tempUnit.index);
    await p.setInt('windUnit', windUnit.index);
    await p.setInt('pressureUnit', pressureUnit.index);
    await p.setBool('autoTheme', autoTheme);
    await p.setBool('severeAlerts', severeAlerts);
    await p.setBool('rainAlerts', rainAlerts);
  }

  void _set(VoidCallback change) {
    change();
    notifyListeners();
    _save();
  }

  void setTempUnit(TempUnit v) => _set(() => tempUnit = v);
  void setWindUnit(WindUnit v) => _set(() => windUnit = v);
  void setPressureUnit(PressureUnit v) => _set(() => pressureUnit = v);
  void setAutoTheme(bool v) => _set(() => autoTheme = v);
  void setSevereAlerts(bool v) => _set(() => severeAlerts = v);
  void setRainAlerts(bool v) => _set(() => rainAlerts = v);
}
