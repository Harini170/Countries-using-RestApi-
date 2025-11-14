import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:truckrrinformationservicespvtltd/models/country_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://restcountries.com/v3.1';

  Future<List<Country>> getAllCountries() async {
    try {
      // ✅ CORRECT ENDPOINT
      final String apiUrl = 'https://restcountries.com/v3.1/all';
      print('🌍 Calling API: $apiUrl');

      final response = await http.get(Uri.parse(apiUrl));

      print('📊 Response Status: ${response.statusCode}');
      print('📊 Response Body Length: ${response.body.length}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('✅ SUCCESS: Got ${data.length} countries');

        // Convert and sort countries
        final countries = data.map((json) => Country.fromJson(json)).toList();
        countries.sort((a, b) => a.name.compareTo(b.name));

        return countries;
      } else {
        print('❌ API ERROR: ${response.statusCode} - ${response.reasonPhrase}');
        print('❌ Response body: ${response.body}');
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      print('❌ NETWORK ERROR: $e');
      print('❌ Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  Future<List<Country>> getCountryByName(String name) async {
    try {
      print('🌍 Calling API: $_baseUrl/name/$name');
      final response = await http.get(Uri.parse('$_baseUrl/name/$name'));

      print('📊 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('✅ Got ${data.length} countries from NAME endpoint for: $name');
        return data.map((json) => Country.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        print('⚠️ Country not found: $name');
        return [];
      } else {
        print('❌ API Error: ${response.statusCode} - ${response.body}');
        throw Exception(
          'API Error: ${response.statusCode} - ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      print('❌ Network Error: $e');
      throw Exception('Network Error: Please check your internet connection');
    }
  }

  Future<List<Country>> searchCountries(String query) async {
    if (query.isEmpty) {
      return await getAllCountries();
    }

    try {
      return await getCountryByName(query);
    } catch (e) {
      print('⚠️ Search failed for: $query, error: $e');
      return [];
    }
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2));

    if (email == 'admin@gmail.com' && password == '123456') {
      return true;
    } else {
      return false;
    }
  }
}
