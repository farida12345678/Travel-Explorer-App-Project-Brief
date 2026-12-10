
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../providers/country_provider.dart';
import '../services/weather_service.dart';

class CompareCountriesScreen extends StatefulWidget {
  const CompareCountriesScreen({super.key});

  @override
  State<CompareCountriesScreen> createState() =>
      _CompareCountriesScreenState();
}

class _CompareCountriesScreenState
    extends State<CompareCountriesScreen> {
  Country? firstCountry;
  Country? secondCountry;

  final WeatherService _weatherService = WeatherService();

  Future<Weather>? _firstWeatherFuture;
  Future<Weather>? _secondWeatherFuture;

  static const Color primaryColor = Color(0xFF00796B);

  void _loadFirstWeather(Country country) {
    _firstWeatherFuture = _weatherService.getWeather(
      latitude: country.latitude,
      longitude: country.longitude,
    );
  }

  void _loadSecondWeather(Country country) {
    _secondWeatherFuture = _weatherService.getWeather(
      latitude: country.latitude,
      longitude: country.longitude,
    );
  }

  void _retryFirstWeather() {
    if (firstCountry == null) return;

    setState(() {
      _loadFirstWeather(firstCountry!);
    });
  }

  void _retrySecondWeather() {
    if (secondCountry == null) return;

    setState(() {
      _loadSecondWeather(secondCountry!);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F7),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Comparer deux pays',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return const Center(
              child: Text('Impossible de charger les pays.'),
            );
          }

          final countries = provider.countries;

          if (countries.length < 2) {
            return const Center(
              child: Text('Pas assez de pays disponibles.'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Choisis deux destinations',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                _buildCountryDropdown(
                  label: 'Premier pays',
                  value: firstCountry,
                  countries: countries,
                  onChanged: (country) {
                    setState(() {
                      firstCountry = country;
                      _firstWeatherFuture = null;

                      if (country != null) {
                        _loadFirstWeather(country);
                      }

                      if (firstCountry == secondCountry) {
                        secondCountry = null;
                        _secondWeatherFuture = null;
                      }
                    });
                  },
                ),

                const SizedBox(height: 15),

                _buildCountryDropdown(
                  label: 'Deuxième pays',
                  value: secondCountry,
                  countries: countries,
                  onChanged: (country) {
                    setState(() {
                      secondCountry = country;
                      _secondWeatherFuture = null;

                      if (country != null) {
                        _loadSecondWeather(country);
                      }
                    });
                  },
                ),

                const SizedBox(height: 25),

                if (firstCountry != null &&
                    secondCountry != null) ...[
                  const Text(
                    'Résultat de la comparaison',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildCountryHeader(
                    firstCountry!,
                    secondCountry!,
                  ),

                  const SizedBox(height: 15),

                  _buildComparisonRow(
                    'Capitale',
                    firstCountry!.capital,
                    secondCountry!.capital,
                  ),

                  _buildComparisonRow(
                    'Région',
                    firstCountry!.region,
                    secondCountry!.region,
                  ),

                  _buildComparisonRow(
                    'Population',
                    _formatNumber(firstCountry!.population),
                    _formatNumber(secondCountry!.population),
                  ),

                  _buildComparisonRow(
                    'Monnaie',
                    firstCountry!.currency,
                    secondCountry!.currency,
                  ),

                  _buildComparisonRow(
                    'Latitude',
                    '${firstCountry!.latitude}°',
                    '${secondCountry!.latitude}°',
                  ),

                  _buildComparisonRow(
                    'Longitude',
                    '${firstCountry!.longitude}°',
                    '${secondCountry!.longitude}°',
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Comparaison météorologique',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Conditions météorologiques actuelles',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildWeatherCard(
                          country: firstCountry!,
                          weatherFuture: _firstWeatherFuture,
                          onRetry: _retryFirstWeather,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildWeatherCard(
                          country: secondCountry!,
                          weatherFuture: _secondWeatherFuture,
                          onRetry: _retrySecondWeather,
                        ),
                      ),
                    ],
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Sélectionne deux pays pour afficher '
                          'leur comparaison.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCountryDropdown({
    required String label,
    required Country? value,
    required List<Country> countries,
    required ValueChanged<Country?> onChanged,
  }) {
    final availableCountries = countries.where((country) {
      if (value != null && country.name == value.name) {
        return true;
      }

      if (label == 'Premier pays') {
        return secondCountry == null ||
            country.name != secondCountry!.name;
      }

      return firstCountry == null ||
          country.name != firstCountry!.name;
    }).toList();

    return DropdownButtonFormField<Country>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(
          Icons.public,
          color: primaryColor,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: availableCountries.map((country) {
        return DropdownMenuItem<Country>(
          value: country,
          child: Text(country.name),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildCountryHeader(
      Country first,
      Country second,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _countryCard(first)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'VS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: primaryColor,
            ),
          ),
        ),
        Expanded(child: _countryCard(second)),
      ],
    );
  }

  Widget _countryCard(Country country) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            SizedBox(
              height: 85,
              width: double.infinity,
              child: country.flag.isNotEmpty
                  ? Image.network(
                country.flag,
                fit: BoxFit.contain,
                webHtmlElementStrategy:
                WebHtmlElementStrategy.prefer,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.flag,
                    size: 50,
                    color: Colors.grey,
                  );
                },
              )
                  : const Icon(
                Icons.flag,
                size: 50,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              country.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow(
      String label,
      String firstValue,
      String secondValue,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _displayValue(firstValue),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Text(
                  '|',
                  style: TextStyle(color: Colors.grey),
                ),
                Expanded(
                  child: Text(
                    _displayValue(secondValue),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _displayValue(String value) {
    if (value.trim().isEmpty || value == 'Unknown') {
      return 'Unknown';
    }
    return value;
  }

  Widget _buildWeatherCard({
    required Country country,
    required Future<Weather>? weatherFuture,
    required VoidCallback onRetry,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              country.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const Divider(),

            if (weatherFuture == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Météo non disponible.'),
              )
            else
              FutureBuilder<Weather>(
                future: weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(15),
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          color: Colors.grey,
                          size: 35,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Météo indisponible',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                        TextButton(
                          onPressed: onRetry,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Text('Aucune donnée météo.');
                  }

                  final weather = snapshot.data!;

                  return Column(
                    children: [
                      const Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.orange,
                        size: 35,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${weather.temperature.toStringAsFixed(1)} °C',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _weatherDescription(weather.weatherCode),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Divider(height: 20),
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
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _weatherInfo(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        children: [
          Icon(icon, color: primaryColor, size: 19),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ' ',
    );
  }
}
