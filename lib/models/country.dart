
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

  // Transformer les données JSON en objet Country
  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'] ?? {};
    final flags = json['flag'] as Map<String, dynamic>? ?? {};
    final coordinates = json['coordinates'] ?? {};

    final capitals = json['capitals'] as List? ?? [];
    final currencies = json['currencies'] as List? ?? [];

    return Country(
      name: names['common'] ?? 'Unknown',
      flag: (flags['url_png'] ?? '').toString(),
      capital: capitals.isNotEmpty
          ? capitals[0]['name'] ?? 'Unknown'
          : 'Unknown',
      region: json['region'] ?? 'Unknown',
      population: json['population'] ?? 0,
      latitude: (coordinates['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (coordinates['lng'] as num?)?.toDouble() ?? 0.0,
      currency: currencies.isNotEmpty
          ? currencies[0]['code'] ?? 'Unknown'
          : 'Unknown',
    );
  }
}

