import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../providers/country_provider.dart';
import '../services/weather_service.dart';

const Color bgColor = Color(0xFF080F20);
const Color panelColor = Color(0xFF121E35);
const Color cyanColor = Color(0xFF36E0D0);
const Color purpleColor = Color(0xFF8B7CFF);
const Color mutedColor = Color(0xFF91A1BA);

class CompareCountriesScreen extends StatefulWidget {
  const CompareCountriesScreen({super.key});

  @override
  State<CompareCountriesScreen> createState() => _CompareCountriesScreenState();
}

class _CompareCountriesScreenState extends State<CompareCountriesScreen> {
  Country? firstCountry;
  Country? secondCountry;

  final WeatherService _weatherService = WeatherService();

  Future<Weather>? _firstWeatherFuture;
  Future<Weather>? _secondWeatherFuture;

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
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: cyanColor),
        title: const Text(
          'Comparer deux pays',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: cyanColor),
            );
          }

          if (provider.error != null) {
            return const Center(
              child: Text(
                'Impossible de charger les pays.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final countries = provider.countries;

          if (countries.length < 2) {
            return const Center(
              child: Text(
                'Pas assez de pays disponibles.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.compare_arrows_rounded,
                  color: cyanColor,
                  size: 42,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Compare tes destinations',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Découvre les différences entre deux pays.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedColor, fontSize: 13),
                ),
                const SizedBox(height: 25),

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

                      if (firstCountry != null &&
                          secondCountry != null &&
                          firstCountry!.name == secondCountry!.name) {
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

                if (firstCountry != null && secondCountry != null) ...[
                  _sectionTitle(
                    'Résultat de la comparaison',
                    Icons.analytics_outlined,
                  ),
                  const SizedBox(height: 16),

                  _buildCountryHeader(firstCountry!, secondCountry!),

                  const SizedBox(height: 15),

                  _buildComparisonRow(
                    'Capitale',
                    firstCountry!.capital,
                    secondCountry!.capital,
                    Icons.location_city,
                  ),
                  _buildComparisonRow(
                    'Région',
                    firstCountry!.region,
                    secondCountry!.region,
                    Icons.public,
                  ),
                  _buildComparisonRow(
                    'Population',
                    _formatNumber(firstCountry!.population),
                    _formatNumber(secondCountry!.population),
                    Icons.groups_outlined,
                  ),
                  _buildComparisonRow(
                    'Monnaie',
                    firstCountry!.currency,
                    secondCountry!.currency,
                    Icons.currency_exchange,
                  ),
                  _buildComparisonRow(
                    'Latitude',
                    '${firstCountry!.latitude}°',
                    '${secondCountry!.latitude}°',
                    Icons.explore_outlined,
                  ),
                  _buildComparisonRow(
                    'Longitude',
                    '${firstCountry!.longitude}°',
                    '${secondCountry!.longitude}°',
                    Icons.explore,
                  ),

                  const SizedBox(height: 20),

                  _sectionTitle(
                    'Comparaison météorologique',
                    Icons.cloud_outlined,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Conditions météorologiques actuelles',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                  const SizedBox(height: 16),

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
                      const SizedBox(width: 12),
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
                  _buildEmptySelection(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: cyanColor, size: 22),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySelection() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cyanColor.withValues(alpha: 0.15)),
      ),
      child: const Column(
        children: [
          Icon(Icons.travel_explore, size: 45, color: cyanColor),
          SizedBox(height: 12),
          Text(
            'Choisis deux pays',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Sélectionne deux destinations ci-dessus '
            'pour découvrir leur comparaison.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 13),
          ),
        ],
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
        return secondCountry == null || country.name != secondCountry!.name;
      }

      return firstCountry == null || country.name != firstCountry!.name;
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: cyanColor.withValues(alpha: 0.20)),
      ),
      child: DropdownButtonFormField<Country>(
        initialValue: value,
        isExpanded: true,
        dropdownColor: panelColor,
        iconEnabledColor: cyanColor,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: mutedColor),
          prefixIcon: const Icon(Icons.public, color: cyanColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: cyanColor),
          ),
        ),
        items: availableCountries.map((country) {
          return DropdownMenuItem<Country>(
            value: country,
            child: Text(
              country.name,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildCountryHeader(Country first, Country second) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _countryCard(first)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 9, vertical: 30),
          child: Text(
            'VS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: cyanColor,
            ),
          ),
        ),
        Expanded(child: _countryCard(second)),
      ],
    );
  }

  Widget _countryCard(Country country) {
    return Container(
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: purpleColor.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SizedBox(
              height: 85,
              width: double.infinity,
              child: country.flag.isNotEmpty
                  ? Image.network(
                      country.flag,
                      fit: BoxFit.contain,
                      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.flag_outlined,
                          size: 45,
                          color: mutedColor,
                        );
                      },
                    )
                  : const Icon(
                      Icons.flag_outlined,
                      size: 45,
                      color: mutedColor,
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              country.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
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
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: cyanColor, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cyanColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: Text(
                  _displayValue(firstValue),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              Container(
                width: 1,
                height: 25,
                color: mutedColor.withValues(alpha: 0.3),
              ),
              Expanded(
                child: Text(
                  _displayValue(secondValue),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: cyanColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Text(
            country.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: cyanColor,
              fontSize: 14,
            ),
          ),
          const Divider(color: mutedColor, height: 22),

          if (weatherFuture == null)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Météo non disponible.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
            )
          else
            FutureBuilder<Weather>(
              future: weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(15),
                    child: CircularProgressIndicator(color: cyanColor),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Icon(Icons.cloud_off, color: mutedColor, size: 35),
                      const SizedBox(height: 8),
                      const Text(
                        'Météo indisponible',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                      TextButton(
                        onPressed: onRetry,
                        child: const Text(
                          'Réessayer',
                          style: TextStyle(color: cyanColor),
                        ),
                      ),
                    ],
                  );
                }

                if (!snapshot.hasData) {
                  return const Text(
                    'Aucune donnée météo.',
                    style: TextStyle(color: mutedColor),
                  );
                }

                final weather = snapshot.data!;

                return Column(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      color: Colors.orangeAccent,
                      size: 35,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${weather.temperature.toStringAsFixed(1)} °C',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _weatherDescription(weather.weatherCode),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: mutedColor),
                    ),
                    const Divider(color: mutedColor, height: 20),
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
    );
  }

  Widget _weatherInfo(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Icon(icon, color: cyanColor, size: 19),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: mutedColor, fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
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
