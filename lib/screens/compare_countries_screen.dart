
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                _buildCountryDropdown(
                  label: 'Premier pays',
                  value: firstCountry,
                  countries: countries,
                  onChanged: (country) {
                    setState(() {
                      firstCountry = country;

                      if (firstCountry == secondCountry) {
                        secondCountry = null;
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
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.public),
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
              color: Colors.teal,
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
                color: Colors.teal,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: Text(
                    firstValue,
                    textAlign: TextAlign.center,
                  ),
                ),

                const Text(
                  '|',
                  style: TextStyle(color: Colors.grey),
                ),

                Expanded(
                  child: Text(
                    secondValue,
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

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ' ',
    );
  }
}
