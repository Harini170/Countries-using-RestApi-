import 'package:flutter/foundation.dart';
import 'package:truckrrinformationservicespvtltd/models/country_model.dart';
import 'package:truckrrinformationservicespvtltd/services/api_services.dart';

class CountryViewModel with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Country> _allCountries = [];
  bool _isLoadingAll = false;
  String _errorMessageAll = '';

  List<Country> _indiaData = [];
  bool _isLoadingIndia = false;
  String _errorMessageIndia = '';

  List<Country> _searchResults = [];
  String _searchQuery = '';
  bool _isSearching = false;

  List<Country> get allCountries => _allCountries;
  List<Country> get indiaData => _indiaData;
  List<Country> get searchResults => _searchResults;
  bool get isLoadingAll => _isLoadingAll;
  bool get isLoadingIndia => _isLoadingIndia;
  bool get isSearching => _isSearching;
  String get errorMessageAll => _errorMessageAll;
  String get errorMessageIndia => _errorMessageIndia;
  String get searchQuery => _searchQuery;

  Future<void> loadAllCountries() async {
    _isLoadingAll = true;
    _errorMessageAll = '';
    notifyListeners();

    try {
      _allCountries = await _apiService.getAllCountries();
      _errorMessageAll = '';
      print('✅ Successfully loaded ${_allCountries.length} countries');
    } catch (e) {
      _errorMessageAll = _getUserFriendlyError(e);
      _allCountries = [];
      print('❌ Error loading countries: $e');
    } finally {
      _isLoadingAll = false;
      notifyListeners();
    }
  }

  Future<void> loadIndiaData() async {
    _isLoadingIndia = true;
    _errorMessageIndia = '';
    notifyListeners();

    try {
      _indiaData = await _apiService.getCountryByName('india');
      if (_indiaData.isEmpty) {
        _errorMessageIndia = 'No data found for India';
      } else {
        _errorMessageIndia = '';
        print('✅ Successfully loaded India data');
      }
    } catch (e) {
      _errorMessageIndia = _getUserFriendlyError(e);
      _indiaData = [];
      print('❌ Error loading India data: $e');
    } finally {
      _isLoadingIndia = false;
      notifyListeners();
    }
  }

  Future<void> searchCountries(String query) async {
    _searchQuery = query;
    _isSearching = true;
    notifyListeners();

    if (query.isEmpty) {
      _searchResults = _allCountries;
      _isSearching = false;
      notifyListeners();
      return;
    }

    try {
      _searchResults = await _apiService.searchCountries(query);
      print('✅ Search found ${_searchResults.length} results for: $query');
    } catch (e) {
      _searchResults = [];
      print('❌ Search error: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  String _getUserFriendlyError(dynamic error) {
    final errorString = error.toString();

    if (errorString.contains('400')) {
      return 'Bad request - Please check the API endpoint';
    } else if (errorString.contains('404')) {
      return 'Data not found - The requested resource was not found';
    } else if (errorString.contains('500')) {
      return 'Server error - Please try again later';
    } else if (errorString.contains('SocketException') ||
        errorString.contains('Network is unreachable')) {
      return 'Network error - Please check your internet connection';
    } else if (errorString.contains('Failed host lookup')) {
      return 'Cannot connect to server - Please check your internet connection';
    } else if (errorString.contains('Timeout')) {
      return 'Request timeout - Please try again';
    } else {
      return 'An error occurred: $errorString';
    }
  }

  void clearAllError() {
    _errorMessageAll = '';
    notifyListeners();
  }

  void clearIndiaError() {
    _errorMessageIndia = '';
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = _allCountries;
    _isSearching = false;
    notifyListeners();
  }
}
