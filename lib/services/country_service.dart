import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/country.dart';

class CountryService {
  static final Uri _countriesUri = Uri.https(
    'flagdex.net',
    '/api/v1/countries.json',
  );

  Future<List<Country>> getAllCountries() async {
    try {
      final response = await http
          .get(_countriesUri)
          .timeout(const Duration(seconds: 20));

      debugPrint('URL Flagdex : $_countriesUri');
      debugPrint('Statut HTTP : ${response.statusCode}');

      if (response.statusCode != 200) {
        throw Exception(
          'Erreur API : ${response.statusCode} - ${response.body}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      final List<dynamic> rawList = _extractCountries(decoded);

      final countries = rawList.whereType<Map<String, dynamic>>().map((item) {
        // Récupération du code ISO à deux lettres.
        final iso2 = (item['iso2'] ?? '').toString().trim().toLowerCase();

        // Création de l'URL PNG du drapeau.
        final flagUrl = iso2.isNotEmpty
            ? 'https://flagcdn.com/w320/$iso2.png'
            : '';

        // Copie des données originales.
        final countryData = Map<String, dynamic>.from(item);

        // Remplacement du drapeau SVG par le drapeau PNG.
        countryData['flag'] = {
          'url_png': flagUrl,
          'url_svg': '',
          'emoji': item['flagEmoji'] ?? '',
        };

        return Country.fromJson(countryData);
      }).toList();

      // Classement alphabétique.
      countries.sort((a, b) => a.name.compareTo(b.name));

      debugPrint('Nombre de pays chargés : ${countries.length}');

      if (countries.isNotEmpty) {
        debugPrint('Premier pays : ${countries.first.name}');
        debugPrint('Premier drapeau PNG : ${countries.first.flag}');
      }

      return countries;
    } catch (e) {
      debugPrint('Erreur Flagdex : $e');
      throw Exception('Impossible de charger les pays : $e');
    }
  }

  List<dynamic> _extractCountries(dynamic decoded) {
    // Cas 1 : le JSON contient directement une liste.
    if (decoded is List) {
      return decoded;
    }

    // Cas 2 : la liste est dans un objet JSON.
    if (decoded is Map<String, dynamic>) {
      for (final key in ['countries', 'data', 'items']) {
        final value = decoded[key];

        if (value is List) {
          return value;
        }
      }
    }

    throw Exception(
      'Format JSON Flagdex inattendu : liste des pays introuvable.',
    );
  }
}
