import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// A city returned by the backend city-search endpoint.
class CitySuggestion {
  const CitySuggestion({
    required this.name,
    this.state,
    this.country,
    this.lat,
    this.lon,
  });

  final String name;
  final String? state;
  final String? country;
  final double? lat;
  final double? lon;

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      name: json['name']?.toString() ?? '',
      state: json['state']?.toString(),
      country: json['country']?.toString(),
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
    );
  }

  /// A more precise name to use when requesting the weather.
  String get searchQuery {
    return [
      name,
      if (state != null && state!.isNotEmpty) state!,
      if (country != null && country!.isNotEmpty) country!,
    ].join(',');
  }

  /// Name shown to the user in the suggestions list.
  String get displayName {
    return [
      name,
      if (state != null && state!.isNotEmpty) state!,
      if (country != null && country!.isNotEmpty) country!,
    ].join(', ');
  }
}

/// Connects to the online FastAPI backend.
class WeatherApi {
  WeatherApi({String? baseUrl, http.Client? client})
    : baseUrl = baseUrl ?? defaultBaseUrl,
      _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const String productionBaseUrl =
      'https://weather-app-5fmx.onrender.com';

  static String get defaultBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');

    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }

    return productionBaseUrl;
  }

  Uri _endpoint(String path, Map<String, String> parameters) {
    return Uri.parse(baseUrl).replace(path: path, queryParameters: parameters);
  }

  /// Fetches current weather for a city.
  Future<WeatherData> fetchCurrent(String city) async {
    final uri = _endpoint('/weather/current', {'city': city});

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw ApiException(
        _getErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is! Map) {
        throw const FormatException('Expected a JSON object.');
      }

      return WeatherData.fromJson(
        Map<String, dynamic>.from(decoded),
        fallbackCity: city,
      );
    } on FormatException catch (error) {
      throw ApiException('Invalid weather data: ${error.message}');
    } catch (_) {
      throw ApiException('The server returned unexpected weather data.');
    }
  }

  /// Searches for cities matching the user's input.
  Future<List<CitySuggestion>> searchCities(String query) async {
    final cleanedQuery = query.trim();

    if (cleanedQuery.length < 2) {
      return [];
    }

    final uri = _endpoint('/weather/cities', {'q': cleanedQuery});

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw ApiException(
        _getErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is! List) {
        throw const FormatException('Expected a JSON list.');
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) => CitySuggestion.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((city) => city.name.isNotEmpty)
          .toList();
    } on FormatException catch (error) {
      throw ApiException('Invalid city search data: ${error.message}');
    } catch (_) {
      throw ApiException('The server returned unexpected city data.');
    }
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (error) {
      if (error is ApiException) rethrow;

      throw ApiException(
        "Can't connect to the server. Please check your internet connection.",
      );
    }
  }

  String _getErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is Map) {
        if (decoded['detail'] is String) {
          return decoded['detail'] as String;
        }

        if (decoded['message'] is String) {
          return decoded['message'] as String;
        }
      }
    } catch (_) {
      // Use the default error message.
    }

    if (response.statusCode == 404) {
      return 'City not found.';
    }

    if (response.statusCode == 503) {
      return 'Weather service is temporarily unavailable.';
    }

    return 'Server error (${response.statusCode}).';
  }

  void dispose() {
    _client.close();
  }
}
