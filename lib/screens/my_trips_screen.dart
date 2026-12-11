import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../models/country.dart';
import 'country_detail_screen.dart';

const Color bgColor = Color(0xFF080F20);
const Color panelColor = Color(0xFF121E35);
const Color cyanColor = Color(0xFF36E0D0);
const Color purpleColor = Color(0xFF8B7CFF);
const Color mutedColor = Color(0xFF91A1BA);

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  Widget _countryFlag(String flagUrl) {
    if (flagUrl.isEmpty) {
      return const Icon(Icons.flag_outlined, size: 45, color: mutedColor);
    }

    return Image.network(
      flagUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flag_outlined, size: 45, color: mutedColor);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        centerTitle: true,
        title: const Text(
          'MY TRAVEL SPACE',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {
          final List<Country> favorites = provider.favoriteCountries;

          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: panelColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF34476B)),
                        boxShadow: [
                          BoxShadow(
                            color: purpleColor.withOpacity(0.12),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.travel_explore,
                        size: 65,
                        color: cyanColor,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'Ton espace voyage est vide',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ajoute tes destinations préférées pour '
                      'les retrouver facilement ici.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 18),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF173B51), Color(0xFF27264F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF34476B)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flight_takeoff,
                        color: cyanColor,
                        size: 40,
                      ),
                      const SizedBox(width: 17),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MES DESTINATIONS',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              '${favorites.length} pays sauvegardés',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.auto_awesome,
                        color: purpleColor,
                        size: 25,
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 19),
                child: Text(
                  'MES VOYAGES',
                  style: TextStyle(
                    color: cyanColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final country = favorites[index];

                    return Container(
                      decoration: BoxDecoration(
                        color: panelColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF263753)),
                        boxShadow: [
                          BoxShadow(
                            color: purpleColor.withOpacity(0.04),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CountryDetailScreen(country: country),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(
                                    Icons.bookmark,
                                    color: purpleColor,
                                    size: 18,
                                  ),
                                  IconButton(
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                    tooltip: 'Retirer des favoris',
                                    icon: const Icon(
                                      Icons.favorite,
                                      color: Colors.pinkAccent,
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
                              Text(
                                country.capital,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: mutedColor,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
