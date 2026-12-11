import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'models/country.dart';
import 'screens/country_detail_screen.dart';
import 'screens/my_trips_screen.dart';
import 'screens/compare_countries_screen.dart';

const Color bgColor = Color(0xFF080F20);
const Color panelColor = Color(0xFF121E35);
const Color cyanColor = Color(0xFF36E0D0);
const Color purpleColor = Color(0xFF8B7CFF);
const Color mutedColor = Color(0xFF91A1BA);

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
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: cyanColor,
          secondary: purpleColor,
          surface: panelColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          foregroundColor: Colors.white,
          elevation: 0,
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
  final TextEditingController searchController = TextEditingController();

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

  void _openCompare() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CompareCountriesScreen()),
    );
  }

  void _openTrips() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyTripsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.travel_explore, color: cyanColor, size: 27),
            SizedBox(width: 10),
            Text(
              'TRAVEL EXPLORER',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Comparer les pays',
            onPressed: _openCompare,
            icon: const Icon(Icons.compare_arrows, color: cyanColor),
          ),
          IconButton(
            tooltip: 'Mes voyages',
            onPressed: _openTrips,
            icon: const Icon(Icons.favorite_border, color: purpleColor),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EXPLORE THE WORLD',
                      style: TextStyle(
                        color: cyanColor,
                        fontSize: 11,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Où veux-tu aller ?',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Découvre de nouvelles destinations.',
                      style: TextStyle(color: mutedColor, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: searchController,
                      onChanged: provider.searchCountries,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un pays...',
                        hintStyle: const TextStyle(color: mutedColor),
                        prefixIcon: const Icon(Icons.search, color: cyanColor),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close, color: mutedColor),
                          onPressed: () {
                            searchController.clear();
                            provider.searchCountries('');
                          },
                        ),
                        filled: true,
                        fillColor: panelColor,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFF263753),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: cyanColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: provider.selectedRegion,
                      dropdownColor: panelColor,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Région',
                        labelStyle: const TextStyle(color: mutedColor),
                        prefixIcon: const Icon(
                          Icons.public,
                          color: purpleColor,
                        ),
                        filled: true,
                        fillColor: panelColor,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFF263753),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: purpleColor),
                        ),
                      ),
                      items: regions.map((region) {
                        return DropdownMenuItem<String>(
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
              Expanded(child: _buildCountryList(provider)),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: panelColor,
          border: Border(top: BorderSide(color: Color(0xFF263753))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _bottomAction(Icons.explore, 'Explorer', true, () {}),
                _bottomAction(
                  Icons.compare_arrows,
                  'Comparer',
                  false,
                  _openCompare,
                ),
                _bottomAction(Icons.favorite, 'Voyages', false, _openTrips),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomAction(
    IconData icon,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    final color = selected ? cyanColor : mutedColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountryList(CountryProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: cyanColor));
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 55, color: mutedColor),
            const SizedBox(height: 15),
            const Text('Impossible de charger les pays.'),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.loadCountries,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final List<Country> countries = provider.filteredCountries;

    if (countries.isEmpty) {
      return const Center(
        child: Text('Aucun pays trouvé.', style: TextStyle(color: mutedColor)),
      );
    }

    return RefreshIndicator(
      color: cyanColor,
      backgroundColor: panelColor,
      onRefresh: provider.loadCountries,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 13,
          mainAxisSpacing: 13,
          childAspectRatio: 0.78,
        ),
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          final favorite = provider.isFavorite(country.name);

          return Container(
            decoration: BoxDecoration(
              color: panelColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF263753)),
              boxShadow: [
                BoxShadow(
                  color: cyanColor.withOpacity(0.05),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CountryDetailScreen(country: country),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.public, color: cyanColor, size: 18),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            color: favorite ? Colors.pinkAccent : mutedColor,
                            size: 21,
                          ),
                          onPressed: () {
                            provider.toggleFavorite(country);
                          },
                        ),
                      ],
                    ),
                    Expanded(child: _countryFlag(country.flag)),
                    const SizedBox(height: 10),
                    Text(
                      country.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 13,
                          color: purpleColor,
                        ),
                        Flexible(
                          child: Text(
                            country.capital,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: mutedColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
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

  Widget _countryFlag(String flagUrl) {
    if (flagUrl.isEmpty) {
      return const Icon(Icons.flag, color: mutedColor, size: 45);
    }

    return Image.network(
      flagUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flag_outlined, color: mutedColor, size: 45);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(color: cyanColor, strokeWidth: 2),
          ),
        );
      },
    );
  }
}
