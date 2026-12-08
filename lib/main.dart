
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'models/country.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        useMaterial3: true,
      ),
      home: const ExploreScreen(),
    );
  }
}

// Écran principal
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Contrôleur de la barre de recherche
  final TextEditingController searchController =
  TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer ✈️'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: Consumer<CountryProvider>(
        builder: (context, provider, child) {

          // 1. Chargement des pays
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // 2. Gestion des erreurs
          if (provider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: provider.loadCountries,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Aucun pays disponible
          if (provider.countries.isEmpty) {
            return const Center(
              child: Text('Aucun pays trouvé.'),
            );
          }

          // 4. Barre de recherche et grille des pays
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [

                // Barre de recherche
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    provider.searchCountries(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Rechercher un pays...',
                    prefixIcon: const Icon(Icons.search),

                    // Bouton pour effacer la recherche
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        provider.searchCountries('');
                      },
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Nombre de pays affichés
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${provider.filteredCountries.length} pays trouvés',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Résultats de recherche
                Expanded(
                  child: provider.filteredCountries.isEmpty
                      ? const Center(
                    child: Text('Aucun pays trouvé.'),
                  )
                      : GridView.builder(
                    itemCount:
                    provider.filteredCountries.length,

                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),


                        itemBuilder: (context, index) {
                        final Country country =
                        provider.filteredCountries[index];

                        debugPrint(
                        'Pays : ${country.name} | '
                        'Drapeau : ${country.flag}',
                    );

                      return Card(

                        clipBehavior: Clip.antiAlias,
                        elevation: 3,

                        child: Column(
                          children: [

                            // Drapeau du pays
                            Expanded(
                              child: country.flag.isNotEmpty
                                  ? Image.network(
                                country.flag,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.contain,

                                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,

                                loadingBuilder:
                                    (context, child, progress) {
                                  if (progress == null) {
                                    return child;
                                  }

                                  return const Center(
                                    child:
                                    CircularProgressIndicator(),
                                  );
                                },

                                errorBuilder:
                                    (context, error, stackTrace) {
                                  debugPrint(
                                    'Erreur drapeau ${country.name} : $error',
                                  );

                                  return const Center(
                                    child: Icon(
                                      Icons.flag,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              )
                                  : const Center(
                                child: Icon(
                                  Icons.flag,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                            ),

                            // Nom du pays et capitale
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  Text(
                                    country.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    country.capital,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
