
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'models/country.dart';
import 'screens/country_detail_screen.dart';
import 'screens/my_trips_screen.dart';
import 'screens/compare_countries_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CountryProvider()..loadCountries(),
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel Explorer',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF5F7F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const ExploreScreen(),
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController searchController =
  TextEditingController();

  final List<String> regions = [
    'All',
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];

  String regionLabel(String region) {
    switch (region) {
      case 'All':
        return 'Toutes les régions';
      case 'Africa':
        return 'Afrique';
      case 'Americas':
        return 'Amériques';
      case 'Asia':
        return 'Asie';
      case 'Europe':
        return 'Europe';
      case 'Oceania':
        return 'Océanie';
      default:
        return region;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🌍 Travel Explorer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Comparer deux pays',
            icon: const Icon(Icons.compare_arrows),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const CompareCountriesScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'My Trips',
            icon: const Icon(Icons.flight_takeoff),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyTripsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      onChanged: provider.searchCountries,
                      decoration: InputDecoration(
                        hintText: 'Rechercher un pays...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            provider.searchCountries('');
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: provider.selectedRegion,
                      decoration: InputDecoration(
                        labelText: 'Filtrer par région',
                        prefixIcon: const Icon(Icons.public),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: regions.map((region) {
                        return DropdownMenuItem(
                          value: region,
                          child: Text(regionLabel(region)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          provider.filterByRegion(value);
                        }
                      },
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _buildCountryList(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCountryList(CountryProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.teal,
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 60,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            const Text('Impossible de charger les pays.'),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: provider.loadCountries,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final List<Country> countries =
        provider.filteredCountries;

    if (countries.isEmpty) {
      return const Center(
        child: Text('Aucun pays trouvé.'),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadCountries,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          final bool favorite =
          provider.isFavorite(country.name);

          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CountryDetailScreen(country: country),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: favorite
                              ? 'Retirer des favoris'
                              : 'Ajouter aux favoris',
                          icon: Icon(
                            favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: favorite
                                ? Colors.red
                                : Colors.grey,
                          ),
                          onPressed: () {
                            provider.toggleFavorite(country);
                          },
                        ),
                      ],
                    ),

                    Expanded(
                      child: country.flag.isNotEmpty
                          ? Image.network(
                        country.flag,
                        fit: BoxFit.contain,
                        webHtmlElementStrategy:
                        WebHtmlElementStrategy.prefer,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return const Icon(
                            Icons.flag,
                            size: 55,
                            color: Colors.grey,
                          );
                        },
                      )
                          : const Icon(
                        Icons.flag,
                        size: 55,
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

                    const SizedBox(height: 4),

                    Text(
                      '🏙️ ${country.capital}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
