
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';

void main() {
  group('Country model tests', () {
    test('Country crée correctement un pays', () {
      final country = Country(
        name: 'Tunisia',
        flag: 'https://example.com/tn.png',
        capital: 'Tunis',
        region: 'Africa',
        population: 12000000,
        latitude: 34.0,
        longitude: 9.0,
        currency: 'TND',
      );

      expect(country.name, 'Tunisia');
      expect(country.capital, 'Tunis');
      expect(country.region, 'Africa');
      expect(country.population, 12000000);
      expect(country.currency, 'TND');
    });

    test('Country conserve ses coordonnées GPS', () {
      final country = Country(
        name: 'France',
        flag: '',
        capital: 'Paris',
        region: 'Europe',
        population: 68000000,
        latitude: 46.0,
        longitude: 2.0,
        currency: 'EUR',
      );

      expect(country.latitude, 46.0);
      expect(country.longitude, 2.0);
    });
  });
}
