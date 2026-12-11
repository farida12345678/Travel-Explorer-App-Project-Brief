import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

const Color bgColor = Color(0xFF080F20);
const Color panelColor = Color(0xFF121E35);
const Color cyanColor = Color(0xFF36E0D0);
const Color purpleColor = Color(0xFF8B7CFF);
const Color mutedColor = Color(0xFF91A1BA);

class CountryDetailScreen extends StatefulWidget {
  final Country country;

  const CountryDetailScreen({super.key, required this.country});

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  final WeatherService _weatherService = WeatherService();

  late Future<Weather> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _loadWeather();
  }

  Future<Weather> _loadWeather() {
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
    if (code == 0) return 'Ciel dégagé';
    if (code == 1) return 'Principalement dégagé';
    if (code == 2) return 'Partiellement nuageux';
    if (code == 3) return 'Couvert';
    if (code == 45 || code == 48) return 'Brouillard';
    if (code >= 51 && code <= 57) return 'Bruine';
    if (code >= 61 && code <= 67) return 'Pluie';
    if (code >= 71 && code <= 77) return 'Neige';
    if (code >= 80 && code <= 82) return 'Averses';
    if (code >= 85 && code <= 86) return 'Averses de neige';
    if (code >= 95) return 'Orage';
    return 'Conditions variables';
  }

  Widget _countryFlag(String flagUrl) {
    if (flagUrl.isEmpty) {
      return const Icon(Icons.flag_outlined, size: 65, color: mutedColor);
    }

    return Image.network(
      flagUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flag_outlined, size: 65, color: mutedColor);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return const Center(
          child: SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(color: cyanColor, strokeWidth: 2),
          ),
        );
      },
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF263753)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: cyanColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: cyanColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? 'Unknown' : value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weatherCard() {
    return FutureBuilder<Weather>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _weatherPanel(
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: cyanColor),
                    SizedBox(height: 15),
                    Text('Connexion météo en cours...'),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return _weatherPanel(
            Column(
              children: [
                const Icon(Icons.cloud_off, color: mutedColor, size: 42),
                const SizedBox(height: 10),
                const Text('Météo indisponible'),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: _retryWeather,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return _weatherPanel(const Text('Aucune donnée météo disponible.'));
        }

        final weather = snapshot.data!;

        return _weatherPanel(
          Column(
            children: [
              const Icon(Icons.wb_sunny_outlined, color: cyanColor, size: 48),
              const SizedBox(height: 10),
              Text(
                '${weather.temperature.toStringAsFixed(1)} °C',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _weatherDescription(weather.weatherCode),
                style: const TextStyle(color: mutedColor),
              ),
              const Divider(height: 30, color: Color(0xFF263753)),
              _weatherInfo(
                Icons.thermostat,
                'Ressenti',
                '${weather.apparentTemperature.toStringAsFixed(1)} °C',
              ),
              _weatherInfo(
                Icons.water_drop_outlined,
                'Humidité',
                '${weather.humidity} %',
              ),
              _weatherInfo(
                Icons.air,
                'Vent',
                '${weather.windSpeed.toStringAsFixed(1)} km/h',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _weatherPanel(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF263753)),
      ),
      child: child,
    );
  }

  Widget _weatherInfo(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: purpleColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: const TextStyle(color: mutedColor)),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final country = widget.country;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text(
          'DESTINATION DETAILS',
          style: TextStyle(
            fontSize: 14,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF172C4A), Color(0xFF20234A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF34476B)),
              ),
              child: Column(
                children: [
                  const Text(
                    'YOUR NEXT DESTINATION',
                    style: TextStyle(
                      color: cyanColor,
                      fontSize: 10,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(height: 130, child: _countryFlag(country.flag)),
                  const SizedBox(height: 18),
                  Text(
                    country.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    country.capital,
                    style: const TextStyle(color: cyanColor, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 27),
            const Text(
              'INFORMATIONS DU PAYS',
              style: TextStyle(
                color: cyanColor,
                letterSpacing: 2,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            _infoCard(Icons.public, 'Région', country.region),
            const SizedBox(height: 10),
            _infoCard(
              Icons.people_alt_outlined,
              'Population',
              country.population.toString(),
            ),
            const SizedBox(height: 10),
            _infoCard(Icons.currency_exchange, 'Monnaie', country.currency),
            const SizedBox(height: 10),
            _infoCard(
              Icons.location_on_outlined,
              'Latitude',
              '${country.latitude}°',
            ),
            const SizedBox(height: 10),
            _infoCard(
              Icons.explore_outlined,
              'Longitude',
              '${country.longitude}°',
            ),
            const SizedBox(height: 28),
            const Text(
              'LIVE WEATHER',
              style: TextStyle(
                color: cyanColor,
                letterSpacing: 2,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            _weatherCard(),
          ],
        ),
      ),
    );
  }
}
