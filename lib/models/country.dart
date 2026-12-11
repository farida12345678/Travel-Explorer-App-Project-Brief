class Country {
  final String name;
  final String flag;
  final String capital;
  final String region;
  final int population;
  final double latitude;
  final double longitude;
  final String currency;

  Country({
    required this.name,
    required this.flag,
    required this.capital,
    required this.region,
    required this.population,
    required this.latitude,
    required this.longitude,
    required this.currency,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    // Nom du pays
    final name = (json['name'] ?? 'Unknown').toString();

    // Récupération du drapeau PNG préparé par CountryService
    final flagData = json['flag'];
    String flag = '';

    if (flagData is Map) {
      flag = (flagData['url_png'] ?? '').toString();
    }

    // Capitale
    final rawCapital = json['capital'];
    String capital = 'Unknown';

    if (rawCapital is List && rawCapital.isNotEmpty) {
      capital = rawCapital.first.toString();
    } else if (rawCapital is String && rawCapital.isNotEmpty) {
      capital = rawCapital;
    }

    // Région
    final region = (json['region'] ?? 'Unknown').toString();

    // Population
    final population = (json['population'] as num?)?.toInt() ?? 0;

    // Coordonnées géographiques
    final latlng = json['latlng'];
    double latitude = 0.0;
    double longitude = 0.0;

    if (latlng is List && latlng.length >= 2) {
      latitude = (latlng[0] as num?)?.toDouble() ?? 0.0;
      longitude = (latlng[1] as num?)?.toDouble() ?? 0.0;
    }

    // Monnaie
    final currencies = json['currencies'];
    String currency = 'Unknown';

    if (currencies is List && currencies.isNotEmpty) {
      final firstCurrency = currencies.first;

      if (firstCurrency is Map) {
        currency = (firstCurrency['code'] ?? 'Unknown').toString();
      }
    }

    return Country(
      name: name,
      flag: flag,
      capital: capital,
      region: region,
      population: population,
      latitude: latitude,
      longitude: longitude,
      currency: currency,
    );
  }
}
