
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';
import 'package:flutter/foundation.dart';
class CountryService {
  static const String baseUrl =
      'https://api.restcountries.com/countries/v5';

  static const String apiKey =
  String.fromEnvironment('RC_API_KEY');

  Future<List<Country>> getAllCountries() async {

    if (apiKey.isEmpty) {
      throw Exception('Clé API manquante.');
    }
    debugPrint('Clé API présente : ${apiKey.isNotEmpty}');
    debugPrint('Longueur de la clé : ${apiKey.length}');

    final List<Country> countries = [];

    try {
      for (int offset = 0; offset < 300; offset += 100) {
        final url = Uri.parse(
          '$baseUrl?limit=100&offset=$offset'
              '&response_fields=names.common,codes.alpha_2,'
              'flag.url_png,capitals,region,population,'
              'currencies,coordinates,area.kilometers',
        );

        final response = await http.get(
          url,
          headers: {
            'Authorization': 'Bearer $apiKey',
          },
        );

        if (response.statusCode != 200) {
          throw Exception(
            'Erreur API : ${response.statusCode} '
                '- Réponse : ${response.body}',
          );
        }

        final Map<String, dynamic> decoded =
        jsonDecode(response.body);

        final List<dynamic> objects =
        decoded['data']['objects'];

        debugPrint('Nom du premier pays : ${objects.first['names']}');
        debugPrint('Données du drapeau : ${objects.first['flag']}');

        countries.addAll(
          objects.map(
                (json) => Country.fromJson(json),
          ),
        );
        debugPrint('Drapeau récupéré : ${countries.last.flag}');
        debugPrint('URL du premier drapeau : ${countries.first.flag}');

        final bool hasMore =
            decoded['data']['meta']['more'] == true;

        if (!hasMore) break;
      }

      return countries;
    } catch (e) {
      throw Exception('Impossible de charger les pays : $e');
    }
  }
}
