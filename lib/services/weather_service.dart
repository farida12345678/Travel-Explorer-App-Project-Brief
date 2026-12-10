
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/weather.dart';

class WeatherService {
  static const String baseUrl =
      'https://api.open-meteo.com/v1/forecast';

  Future<Weather> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    if (latitude == 0 && longitude == 0) {
      throw Exception('Coordonnées GPS invalides.');
    }

    final url = Uri.parse(baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
        'temperature_2m,apparent_temperature,'
            'relative_humidity_2m,wind_speed_10m,weather_code',
        'timezone': 'auto',
      },
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur Open-Meteo : ${response.statusCode}',
      );
    }

    final Map<String, dynamic> data =
    jsonDecode(response.body);

    return Weather.fromJson(data);
  }
}
