
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../services/country_service.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _service = CountryService();

  static const String _favoritesKey = 'favorite_countries';

  List<Country> _countries = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  String _selectedRegion = 'All';

  Set<String> _favoriteCountryNames = {};

  List<Country> get countries => _countries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedRegion => _selectedRegion;

  List<Country> get favoriteCountries {
    return _countries.where((country) {
      return _favoriteCountryNames.contains(country.name);
    }).toList();
  }

  bool isFavorite(String countryName) {
    return _favoriteCountryNames.contains(countryName);
  }

  List<Country> get filteredCountries {
    return _countries.where((country) {
      final matchesSearch = country.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      final matchesRegion = _selectedRegion == 'All' ||
          country.region == _selectedRegion;

      return matchesSearch && matchesRegion;
    }).toList();
  }

  void searchCountries(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void filterByRegion(String region) {
    _selectedRegion = region;
    notifyListeners();
  }

  // Charger les favoris depuis le stockage local.
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedFavorites =
        prefs.getStringList(_favoritesKey) ?? [];

    _favoriteCountryNames = savedFavorites.toSet();

    debugPrint('FAVORIS CHARGES : $_favoriteCountryNames');

    notifyListeners();
  }

  // Sauvegarder les favoris dans le stockage local.
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.setStringList(
      _favoritesKey,
      _favoriteCountryNames.toList(),
    );

    debugPrint('SAUVEGARDE FAVORIS : $success');
  }

  // Ajouter ou retirer un pays des favoris.
  Future<void> toggleFavorite(Country country) async {
    if (_favoriteCountryNames.contains(country.name)) {
      _favoriteCountryNames.remove(country.name);
    } else {
      _favoriteCountryNames.add(country.name);
    }

    notifyListeners();

    try {
      await _saveFavorites();
    } catch (e) {
      debugPrint('ERREUR SAUVEGARDE FAVORIS : $e');
    }
  }

  // Charger les favoris et les pays.
  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await loadFavorites();

      _countries = await _service.getAllCountries();

      debugPrint('PAYS CHARGES : ${_countries.length}');
      debugPrint('FAVORIS DISPONIBLES : ${favoriteCountries.length}');
    } catch (e) {
      _error = e.toString();
      debugPrint('ERREUR : $_error');
    }

    _isLoading = false;
    notifyListeners();
  }
}
