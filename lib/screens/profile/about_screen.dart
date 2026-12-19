import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _members = [
    ('A', '2415051006', 'I Putu Budha Aditya'),
    ('B', '2415051089', 'Ni Luh Meka Purwani'),
    ('C', '2415051028', 'Jaysen Natanael Kartiko'),
    ('D', '2415051078', 'Komang Widyasari Devi'),
    ('E', '2415051002', 'Luh Desy Putri Yanti'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'KhasKita',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan dan dukung UMKM serta produk khas Bali.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text('Anggota Tim', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final member in _members)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(member.$1)),
                title: Text(member.$3),
                subtitle: Text('NIM ${member.$2}'),
              ),
            ),
        ],
      ),
    );
  }
}
