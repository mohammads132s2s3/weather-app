enum TempUnit { fahrenheit, celsius }

enum WindUnit { mph, kmh }

enum PressureUnit { inHg, hPa }

/// Converts the backend's metric values (°C, m/s, hPa, m) into display strings.
class Units {
  const Units(this.temp, this.wind, this.pressure);

  final TempUnit temp;
  final WindUnit wind;
  final PressureUnit pressure;

  double _t(double c) => temp == TempUnit.fahrenheit ? c * 9 / 5 + 32 : c;

  String degrees(double c) => '${_t(c).round()}°';

  String windSpeed(double ms) => wind == WindUnit.mph
      ? '${(ms * 2.23694).round()} mph'
      : '${(ms * 3.6).round()} km/h';

  String pressureText(double hpa) => pressure == PressureUnit.inHg
      ? '${(hpa * 0.02953).toStringAsFixed(1)} inHg'
      : '${hpa.round()} hPa';

  String visibility(int meters) => wind == WindUnit.mph
      ? '${(meters / 1609.34).round()} mi'
      : '${(meters / 1000).round()} km';

  static String compass(int deg) {
    const d = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return d[(((deg % 360) / 45).round()) % 8];
  }
}
