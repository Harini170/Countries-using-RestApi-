import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:truckrrinformationservicespvtltd/view_models/country_view_model.dart';
import 'package:truckrrinformationservicespvtltd/models/country_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AllCountriesPage extends StatefulWidget {
  const AllCountriesPage({super.key});

  @override
  State<AllCountriesPage> createState() => _AllCountriesPageState();
}

class _AllCountriesPageState extends State<AllCountriesPage> {
  final CountryViewModel _viewModel = CountryViewModel();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChange);
    _loadData();
  }

  @override
  void _testApiDirectly() async {
    print('🧪 ===== TESTING API DIRECTLY =====');
    try {
      final response = await http.get(
        Uri.parse('https://restcountries.com/v3.1/all'),
      );
      print('🧪 Test Response Status: ${response.statusCode}');
      print('🧪 Test Response Length: ${response.body.length}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🧪 SUCCESS: Got ${data.length} countries in direct test');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ API Test Success: Got ${data.length} countries'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        print('🧪 FAILED: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ API Test Failed: HTTP ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('🧪 ERROR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ API Test Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.removeListener(_onViewModelChange);
    super.dispose();
  }

  void _onViewModelChange() {
    setState(() {});
  }

  void _loadData() {
    print('🔄 ===== STARTING API CALL =====');
    print('📱 Calling loadAllCountries() from ViewModel');
    _viewModel.loadAllCountries();
  }

  void _searchCountries(String query) {
    if (query.length >= 2) {
      _viewModel.searchCountries(query);
    } else if (query.isEmpty) {
      _viewModel.clearSearch();
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Countries'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_viewModel.isLoadingAll)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
              tooltip: 'Refresh',
            ),
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back to Home',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search countries... (min 2 characters)',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _viewModel.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _viewModel.clearSearch();
                        },
                      )
                    : null,
              ),
              onChanged: _searchCountries,
            ),
          ),

          // ✅ ADD TEST API BUTTON HERE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: _testApiDirectly,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('🧪 Test API Directly (Debug)'),
            ),
          ),

          // API Info Card
          _buildApiInfoCard(),

          // Loading or Error or Content
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildApiInfoCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue),
      ),
      child: Row(
        children: [
          const Icon(Icons.api, color: Colors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'API Endpoint: /all', // ✅ CORRECT ENDPOINT
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'https://restcountries.com/v3.1/all', // ✅ CORRECT URL
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontFamily: 'Monospace',
                  ),
                ),
                if (_viewModel.allCountries.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Loaded ${_viewModel.allCountries.length} countries',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_viewModel.isLoadingAll && _viewModel.allCountries.isEmpty) {
      return _buildLoading();
    }

    if (_viewModel.errorMessageAll.isNotEmpty &&
        _viewModel.allCountries.isEmpty) {
      return _buildError(_viewModel.errorMessageAll, _loadData);
    }

    final countries = _viewModel.searchQuery.isNotEmpty
        ? _viewModel.searchResults
        : _viewModel.allCountries;

    if (_viewModel.isSearching) {
      return Column(
        children: [
          _buildLoading(),
          Expanded(child: _buildCountriesList(countries)),
        ],
      );
    }

    if (_viewModel.searchQuery.isNotEmpty && countries.isEmpty) {
      return _buildNoResults();
    }

    return _buildCountriesList(countries);
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Loading countries...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No countries found for "${_viewModel.searchQuery}"',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _viewModel.clearSearch,
            child: const Text('Clear Search'),
          ),
        ],
      ),
    );
  }

  Widget _buildCountriesList(List<Country> countries) {
    if (countries.isEmpty) {
      return const Center(child: Text('No countries available'));
    }

    return ListView.builder(
      itemCount: countries.length,
      itemBuilder: (context, index) {
        final country = countries[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          elevation: 2,
          child: ListTile(
            leading: Container(
              width: 50,
              height: 35,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Image.network(
                country.flag,
                width: 40,
                height: 30,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.flag, size: 20, color: Colors.grey),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
              ),
            ),
            title: Text(
              country.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Capital: ${country.capital}'),
                Text('Region: ${country.region}'),
                Text('Population: ${_formatNumber(country.population)}'),
              ],
            ),
            trailing: Chip(
              label: Text(
                country.countryCode,
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: Colors.blue[100],
              visualDensity: VisualDensity.compact,
            ),
          ),
        );
      },
    );
  }

  Widget _buildError(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 20),
            const Text(
              'Failed to Load Countries',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go Back'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
