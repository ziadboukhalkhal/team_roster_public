import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // App Icon
            Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            'assets/icon/app_icon.png',
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.groups,
                  size: 60,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      ),
            const SizedBox(height: 24),

            // App Name
            Text(
              'TeamRoster',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // Version
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    'Version ${snapshot.data!.version}',
                    style: const TextStyle(color: Colors.grey),
                  );
                }
                return const Text(
                  'Version 1.0.0',
                  style: TextStyle(color: Colors.grey),
                );
              },
            ),
            const SizedBox(height: 32),

            // Description
            Text(
              'A comprehensive team management app for sports teams. Manage events, lineups, stats, and keep your team connected.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 48),

            // Credits Section
            _buildSectionTitle('Developed By'),
            const SizedBox(height: 16),
            _buildCreditCard(
              icon: Icons.person,
              name: 'Boukhalkhal Ziad',
              role: 'Lead Developer',
              color: Colors.blue,
            ),
            _buildCreditCard(
              icon: Icons.person,
              name: 'El Mehdi Skokni',
              role: 'Developer',
              color: Colors.blue,
            ),
            _buildCreditCard(
              icon: Icons.person,
              name: 'Hamdaoui Khalil',
              role: 'Developer',
              color: Colors.blue,
            ),
            const SizedBox(height: 32),

            // Technologies Used
            _buildSectionTitle('Built With'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _buildTechChip('Flutter', Icons.flutter_dash, Colors.blue),
                _buildTechChip('Firebase', Icons.cloud, Colors.orange),
                _buildTechChip('Dart', Icons.code, Colors.teal),
              ],
            ),
            const SizedBox(height: 64),

            // Footer
            const Divider(),
            const SizedBox(height: 16),
            Text(
              '© ${DateTime.now().year} TeamRoster',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'For sports teams',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCreditCard({
    required IconData icon,
    required String name,
    required String role,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    role,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechChip(String label, IconData icon, Color color) {
    return Chip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}