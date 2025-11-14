import 'package:flutter/material.dart';
import 'package:truckrrinformationservicespvtltd/views/ui/all_countries_page.dart';
import 'package:truckrrinformationservicespvtltd/views/ui/india_screen.dart';
import 'package:truckrrinformationservicespvtltd/views/ui/dashboard_screen.dart';
import 'package:truckrrinformationservicespvtltd/view_models/login_view_model.dart';
import 'package:truckrrinformationservicespvtltd/views/ui/login_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countries API Explorer'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Navigate back to login
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pinkAccent, Colors.purple],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Welcome Message
                const Text(
                  '🌍 Welcome to Countries Explorer!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Choose which API data you want to explore:',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // API 1 Button: All Countries
                _buildApiButton(
                  context,
                  'All Countries API',
                  'https://restcountries.com/v3.1/all',
                  'Get data from all 250+ countries',
                  Icons.public,
                  Colors.blue,
                  const AllCountriesPage(),
                ),
                const SizedBox(height: 20),

                // API 2 Button: India Specific
                _buildApiButton(
                  context,
                  'India Data API',
                  'https://restcountries.com/v3.1/name/india',
                  'Get specific data about India',
                  Icons.flag,
                  Colors.green,
                  const IndiaPage(),
                ),

                const SizedBox(height: 40),
                _buildInfoCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildApiButton(
    BuildContext context,
    String title,
    String apiUrl,
    String description,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ListTile(
          leading: Icon(icon, size: 40, color: color),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(description),
              const SizedBox(height: 5),
              Text(
                apiUrl,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontFamily: 'Monospace',
                ),
              ),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purple),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => page));
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: const Column(
        children: [
          Text(
            '📊 API Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            '• All Countries API: Returns 250+ countries data\n'
            '• India API: Returns specific details about India',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
