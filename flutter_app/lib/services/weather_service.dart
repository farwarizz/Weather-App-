import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/weather_response.dart';

class WeatherService {
  /// 🌐 Correct base URL per platform
  static String get _baseUrl {
    // Flutter Web
    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    // Android REAL DEVICE (same Wi-Fi as PC)
    return 'http://192.168.0.105:3000';
  }

  // =========================
  // 🌆 Fetch by city name
  // =========================
  static Future<WeatherResponse> fetchWeatherByCity(String city) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?city=${Uri.encodeComponent(city)}',
    );

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to fetch weather');
    }

    return _parseResponse(json.decode(res.body));
  }

  // =========================
  // 📍 Fetch by device location
  // =========================
  static Future<WeatherResponse> fetchWeatherByLocation({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon',
    );

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to fetch weather');
    }

    return _parseResponse(json.decode(res.body));
  }

  // =========================
  // 🔧 JSON parser
  // =========================
  static WeatherResponse _parseResponse(Map<String, dynamic> jsonBody) {
    return WeatherResponse(
      cityName: jsonBody['cityName'],
      current: CurrentWeather.fromJson(jsonBody['current']),
      hourly: (jsonBody['hourly'] as List)
          .map((e) => HourlyWeather.fromJson(e))
          .toList(),
      daily: (jsonBody['daily'] as List)
          .map((e) => DailyWeather.fromJson(e))
          .toList(),
      alerts: const [],
    );
  }
}
