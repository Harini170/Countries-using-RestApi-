import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:truckrrinformationservicespvtltd/blocs/country_bloc/country_bloc.dart';
import 'package:truckrrinformationservicespvtltd/blocs/country_bloc/country_state.dart';
import 'package:truckrrinformationservicespvtltd/blocs/country_bloc/country_event.dart';
import 'package:truckrrinformationservicespvtltd/view_models/country_view_model.dart';

class IndiaPage extends StatefulWidget {
  const IndiaPage({super.key});

  @override
  State<IndiaPage> createState() => _IndiaPageState();
}

class _IndiaPageState extends State<IndiaPage> {
  final CountryViewModel _viewModel = CountryViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChange);
    _loadData();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    super.dispose();
  }

  void _onViewModelChange() {
    setState(() {});
  }

  void _loadData() {
    _viewModel.loadIndiaData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('India Data'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_viewModel.isLoadingIndia) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_viewModel.errorMessageIndia.isNotEmpty) {
      return _buildError(_viewModel.errorMessageIndia, _loadData);
    }

    if (_viewModel.indiaData.isEmpty) {
      return const Center(child: Text('No data found for India'));
    }

    return _buildIndiaData(_viewModel.indiaData.first);
  }

  Widget _buildIndiaData(dynamic india) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // API Info Card
          _buildApiInfoCard(),
          const SizedBox(height: 20),

          // Indian Flag
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.green, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.network(
                india.flag,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.flag, size: 80, color: Colors.green),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // India Details Card
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    '🇮🇳 India Details',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDetailRow('Official Name', india.name),
                  _buildDetailRow('Capital', india.capital),
                  _buildDetailRow('Region', india.region),
                  _buildDetailRow(
                    'Population',
                    _formatNumber(india.population),
                  ),
                  _buildDetailRow(
                    'Area',
                    '${_formatNumber(india.area.toInt())} km²',
                  ),
                  _buildDetailRow('Country Code', india.countryCode),
                  if (india.currencies != null && india.currencies!.isNotEmpty)
                    _buildDetailRow('Currencies', india.currencies!.join(', ')),
                  if (india.languages != null && india.languages!.isNotEmpty)
                    _buildDetailRow('Languages', india.languages!.join(', ')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green),
      ),
      child: const Row(
        children: [
          Icon(Icons.api, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'API: /name/india',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'https://restcountries.com/v3.1/name/india',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildError(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Failed to load India data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Retry'),
          ),
        ],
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
