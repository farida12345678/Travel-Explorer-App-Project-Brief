
import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class CountryDetailScreen extends StatefulWidget {
  final Country country;

  const CountryDetailScreen({
    super.key,
    required this.country,
  });

  @override
  State<CountryDetailScreen> createState() =>
      _CountryDetailScreenState();
}

class _CountryDetailScreenState
    extends State<CountryDetailScreen> {
  final WeatherService _weatherService = WeatherService();

  late Future<Weather> _weatherFuture;

  @override
  void initState() {
    super.initState();

    debugPrint('PAGE DETAIL : ${widget.country.name}');
    debugPrint(
      'COORDONNEES : ${widget.country.latitude}, '
          '${widget.country.longitude}',
    );

    _weatherFuture = _loadWeather();
  }

  Future<Weather> _loadWeather() {
    debugPrint('APPEL METEO DEMARRE');

    return _weatherService.getWeather(
      latitude: widget.country.latitude,
      longitude: widget.country.longitude,
    );
  }

  void _retryWeather() {
    setState(() {
      _weatherFuture = _loadWeather();
    });
  }

  String _weatherDescription(int code) {
    if (code == 0) return 'Ciel dégagé ☀️';
    if (code == 1) return 'Principalement dégagé 🌤️';
    if (code == 2) return 'Partiellement nuageux ⛅';
    if (code == 3) return 'Couvert ☁️';
    if (code >= 45 && code <= 48) return 'Brouillard 🌫️';
    if (code >= 51 && code <= 57) return 'Bruine 🌦️';
    if (code >= 61 && code <= 67) return 'Pluie 🌧️';
    if (code >= 71 && code <= 77) return 'Neige ❄️';
    if (code >= 80 && code <= 82) return 'Averses 🌧️';
    if (code >= 85 && code <= 86) return 'Neige 🌨️';
    if (code >= 95) return 'Orage ⛈️';

    return 'Conditions météo variables';
  }

  Widget _buildWeatherInfo(
      IconData icon,
      String title,
      String value,
      ) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(title),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildWeather() {
    return FutureBuilder<Weather>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Column(
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 15),
                  Text('Chargement de la météo...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_off,
                    size: 45,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Impossible de charger la météo.',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _retryWeather,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Text('Aucune donnée météo disponible.');
        }

        final weather = snapshot.data!;

        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(
                  '🌤️ Météo actuelle',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${weather.temperature.toStringAsFixed(1)} °C',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _weatherDescription(weather.weatherCode),
                  style: const TextStyle(fontSize: 17),
                ),
                const Divider(height: 30),
                _buildWeatherInfo(
                  Icons.thermostat,
                  'Ressenti',
                  '${weather.apparentTemperature.toStringAsFixed(1)} °C',
                ),
                _buildWeatherInfo(
                  Icons.water_drop,
                  'Humidité',
                  '${weather.humidity} %',
                ),
                _buildWeatherInfo(
                  Icons.air,
                  'Vitesse du vent',
                  '${weather.windSpeed.toStringAsFixed(1)} km/h',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfo(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.teal),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            if (country.flag.isNotEmpty)
              Image.network(
                country.flag,
                height: 150,
                width: double.infinity,
                fit: BoxFit.contain,
                webHtmlElementStrategy:
                WebHtmlElementStrategy.prefer,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.flag,
                    size: 100,
                    color: Colors.grey,
                  );
                },
              )
            else
              const Icon(Icons.flag, size: 100),

            const SizedBox(height: 20),

            Text(
              country.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            _buildInfo(
              Icons.location_city,
              'Capitale',
              country.capital,
            ),
            _buildInfo(
              Icons.public,
              'Région',
              country.region,
            ),
            _buildInfo(
              Icons.people,
              'Population',
              country.population.toString(),
            ),
            _buildInfo(
              Icons.currency_exchange,
              'Monnaie',
              country.currency,
            ),
            _buildInfo(
              Icons.location_on,
              'Latitude',
              country.latitude.toString(),
            ),
            _buildInfo(
              Icons.map,
              'Longitude',
              country.longitude.toString(),
            ),

            const SizedBox(height: 20),

            _buildWeather(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
