
import 'package:flutter/material.dart';
import '../models/country.dart';
import '../services/country_service.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _service = CountryService();

  List<Country> _countries = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';

  List<Country> get countries => _countries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Recherche des pays
  List<Country> get filteredCountries {
    if (_searchQuery.isEmpty) {
      return _countries;
    }

    return _countries.where((country) {
      return country.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // Modifier le texte recherché
  void searchCountries(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Charger les pays depuis l'API
  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _countries = await _service.getAllCountries();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
