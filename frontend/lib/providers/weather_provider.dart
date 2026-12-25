import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';
import '../services/weather_api.dart';

enum LoadStatus { idle, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  WeatherProvider(this._api);

  static const defaultCity = 'Tehran';

  final WeatherApi _api;

  String city = defaultCity;
  LoadStatus status = LoadStatus.idle;
  WeatherData? weather;
  String? error;

  List<String> saved = [];
  List<String> recent = [];
  final Map<String, WeatherData> savedWeather = {};

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    city = p.getString('city') ?? defaultCity;
    saved = p.getStringList('saved') ?? [];
    recent = p.getStringList('recent') ?? [];
    notifyListeners();
    await load();
    refreshSaved();
  }

  /// Loads [target] (or the current city). Switching city clears stale data.
  Future<void> load([String? target]) async {
    if (target != null && target != city) {
      city = target;
      weather = null;
    }
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      weather = await _api.fetchCurrent(city);
      status = LoadStatus.loaded;
      (await SharedPreferences.getInstance()).setString('city', city);
    } on ApiException catch (e) {
      status = LoadStatus.error;
      error = e.message;
    }
    notifyListeners();
  }

  Future<void> refresh() => load();

  /// Looks a city up without changing the current selection (used by search).
  Future<WeatherData> lookup(String query) => _api.fetchCurrent(query.trim());

  /// Makes an already-fetched result the current city.
  Future<void> useWeather(WeatherData data) async {
    city = data.city;
    weather = data;
    status = LoadStatus.loaded;
    error = null;
    await _addRecent(data.city);
    (await SharedPreferences.getInstance()).setString('city', city);
    notifyListeners();
  }

  bool isSaved(String name) => saved.any((s) => s.toLowerCase() == name.toLowerCase());

  Future<void> toggleSaved(WeatherData data) async {
    if (isSaved(data.city)) {
      await removeSaved(data.city);
    } else {
      saved = [...saved, data.city];
      savedWeather[data.city] = data;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> removeSaved(String name) async {
    saved = saved.where((s) => s.toLowerCase() != name.toLowerCase()).toList();
    savedWeather.remove(name);
    await _persist();
    notifyListeners();
  }

  Future<void> refreshSaved() async {
    await Future.wait(saved.map((name) async {
      try {
        savedWeather[name] = await _api.fetchCurrent(name);
      } on ApiException {
        // Leave the card in its "—" state.
      }
    }));
    notifyListeners();
  }

  Future<void> _addRecent(String name) async {
    recent = [name, ...recent.where((r) => r.toLowerCase() != name.toLowerCase())].take(5).toList();
    await _persist();
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('saved', saved);
    await p.setStringList('recent', recent);
  }
}
