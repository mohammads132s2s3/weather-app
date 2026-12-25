import 'dart:math' as math;

class HourlyForecast {
  const HourlyForecast({required this.time, required this.tempC, required this.conditionId, this.pop});
  final DateTime time; // UTC
  final double tempC;
  final int conditionId;
  final double? pop; // 0..1
}

class DailyForecast {
  const DailyForecast({required this.time, required this.minC, required this.maxC, required this.conditionId, this.pop});
  final DateTime time; // UTC
  final double minC, maxC;
  final int conditionId;
  final double? pop; // 0..1
}

/// Current conditions parsed from `GET /weather/current`.
///
/// The parser targets the OpenWeather "current weather" shape (main/wind/sys/
/// weather[]), accepts that payload wrapped in `data` / `current`, and reads
/// optional `hourly` / `daily` arrays only if the backend sends them.
/// Nothing is invented: absent values stay null and the UI shows "—".
class WeatherData {
  const WeatherData({
    required this.city,
    required this.tempC,
    required this.feelsLikeC,
    required this.minC,
    required this.maxC,
    required this.condition,
    required this.description,
    required this.conditionId,
    required this.tzOffsetSeconds,
    this.country,
    this.humidity,
    this.pressureHpa,
    this.windMs,
    this.windDeg,
    this.gustMs,
    this.visibilityM,
    this.uvIndex,
    this.precipChance,
    this.rain1h,
    this.sunrise,
    this.sunset,
    this.hourly = const [],
    this.daily = const [],
  });

  final String city;
  final String? country;
  final double tempC, feelsLikeC, minC, maxC;
  final int? humidity;
  final double? pressureHpa, windMs, gustMs, uvIndex, precipChance, rain1h;
  final int? windDeg, visibilityM;
  final String condition, description;
  final int conditionId;
  final DateTime? sunrise, sunset; // UTC
  final int tzOffsetSeconds;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  DateTime toLocal(DateTime utc) => utc.toUtc().add(Duration(seconds: tzOffsetSeconds));
  DateTime get localNow => toLocal(DateTime.now());

  static int _minutes(DateTime d) => d.hour * 60 + d.minute;

  /// True between local sunrise and sunset (falls back to 06:00–18:00).
  bool get isDaytime {
    final now = _minutes(localNow);
    if (sunrise == null || sunset == null) return now >= 360 && now < 1080;
    final sr = _minutes(toLocal(sunrise!));
    final ss = _minutes(toLocal(sunset!));
    return sr < ss ? (now >= sr && now < ss) : (now >= sr || now < ss);
  }

  /// Dew point (Magnus formula) derived from temperature and humidity.
  double? get dewPointC {
    final h = humidity;
    if (h == null || h <= 0) return null;
    const a = 17.62, b = 243.12;
    final g = math.log(h / 100) + a * tempC / (b + tempC);
    return b * g / (a - g);
  }

  factory WeatherData.fromJson(Map<String, dynamic> root, {String fallbackCity = ''}) {
    final json = _unwrap(root);
    final main = _map(json['main']);
    final wind = _map(json['wind']);
    final sys = _map(json['sys']);
    final rain = _map(json['rain']);

    final temp = _celsius(main?['temp'] ?? json['temp'] ?? json['temperature']);
    if (temp == null) throw const FormatException('response has no temperature');

    final wRaw = json['weather'];
    final w0 = wRaw is List && wRaw.isNotEmpty ? _map(wRaw.first) : null;
    final condition = (w0?['main'] ?? (wRaw is String ? wRaw : null) ?? json['condition'] ?? 'Unknown').toString();
    final description = (w0?['description'] ?? json['description'] ?? condition).toString();

    final hourlyRaw = json['hourly'] ?? root['hourly'];
    final dailyRaw = json['daily'] ?? root['daily'];

    return WeatherData(
      city: (json['name'] ?? json['city'] ?? fallbackCity).toString(),
      country: (sys?['country'] ?? json['country'])?.toString(),
      tempC: temp,
      feelsLikeC: _celsius(main?['feels_like'] ?? json['feels_like']) ?? temp,
      minC: _celsius(main?['temp_min'] ?? json['temp_min']) ?? temp,
      maxC: _celsius(main?['temp_max'] ?? json['temp_max']) ?? temp,
      humidity: _num(main?['humidity'] ?? json['humidity'])?.round(),
      pressureHpa: _num(main?['pressure'] ?? json['pressure']),
      windMs: _num(wind?['speed'] ?? json['wind_speed']),
      windDeg: _num(wind?['deg'] ?? json['wind_deg'])?.round(),
      gustMs: _num(wind?['gust']),
      visibilityM: _num(json['visibility'])?.round(),
      uvIndex: _num(json['uvi'] ?? json['uv_index']),
      precipChance: _pop(json['pop']),
      rain1h: _num(rain?['1h']),
      condition: condition,
      description: description,
      conditionId: _num(w0?['id'])?.round() ?? 0,
      sunrise: _time(sys?['sunrise'] ?? json['sunrise']),
      sunset: _time(sys?['sunset'] ?? json['sunset']),
      tzOffsetSeconds: _num(json['timezone'])?.round() ?? 0,
      hourly: _hourly(hourlyRaw),
      daily: _daily(dailyRaw),
    );
  }

  static List<HourlyForecast> _hourly(Object? raw) {
    if (raw is! List) return const [];
    final out = <HourlyForecast>[];
    for (final e in raw) {
      final m = _map(e);
      if (m == null) continue;
      final t = _time(m['dt'] ?? m['time']);
      final temp = _celsius(m['temp']);
      if (t == null || temp == null) continue;
      out.add(HourlyForecast(time: t, tempC: temp, conditionId: _condId(m), pop: _pop(m['pop'])));
    }
    return out;
  }

  static List<DailyForecast> _daily(Object? raw) {
    if (raw is! List) return const [];
    final out = <DailyForecast>[];
    for (final e in raw) {
      final m = _map(e);
      if (m == null) continue;
      final t = _time(m['dt'] ?? m['date']);
      final tm = _map(m['temp']);
      final lo = _celsius(tm?['min'] ?? m['temp_min'] ?? m['min']);
      final hi = _celsius(tm?['max'] ?? m['temp_max'] ?? m['max']);
      if (t == null || lo == null || hi == null) continue;
      out.add(DailyForecast(time: t, minC: lo, maxC: hi, conditionId: _condId(m), pop: _pop(m['pop'])));
    }
    return out;
  }

  static int _condId(Map<String, dynamic> m) {
    final w = m['weather'];
    final w0 = w is List && w.isNotEmpty ? _map(w.first) : null;
    return _num(w0?['id'])?.round() ?? 0;
  }
}

Map<String, dynamic>? _map(Object? v) => v is Map ? Map<String, dynamic>.from(v) : null;

double? _num(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

/// OpenWeather returns Kelvin unless `units=metric` is requested. Any value
/// above 150 cannot be a plausible °C reading, so it is treated as Kelvin.
double? _celsius(Object? v) {
  final n = _num(v);
  if (n == null) return null;
  return n > 150 ? n - 273.15 : n;
}

double? _pop(Object? v) {
  final n = _num(v);
  if (n == null) return null;
  return (n > 1 ? n / 100 : n).clamp(0.0, 1.0);
}

DateTime? _time(Object? v) {
  if (v is num) return DateTime.fromMillisecondsSinceEpoch(v.toInt() * 1000, isUtc: true);
  if (v is String) {
    final n = int.tryParse(v);
    if (n != null) return DateTime.fromMillisecondsSinceEpoch(n * 1000, isUtc: true);
    return DateTime.tryParse(v)?.toUtc();
  }
  return null;
}

Map<String, dynamic> _unwrap(Map<String, dynamic> root) {
  if (root['main'] is Map || root.containsKey('temp') || root.containsKey('temperature')) return root;
  for (final k in ['data', 'current', 'weather']) {
    final m = _map(root[k]);
    if (m != null) return m;
  }
  return root;
}
