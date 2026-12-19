import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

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
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Tentang Aplikasi',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header logo + nama aplikasi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9800), Color(0xFFE65100)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33F57C00),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'KhasKita',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Temukan dan dukung UMKM serta produk khas Bali.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Judul anggota
          Row(
            children: [
              const Icon(Icons.groups_outlined, color: _orangeDark, size: 20),
              const SizedBox(width: 6),
              Text(
                'Anggota Tim',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold, color: _orangeDark),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Daftar anggota
          for (final member in _members)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 2,
              shadowColor: const Color(0x33F57C00),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFFFE0B2),
                  child: Text(
                    member.$1,
                    style: const TextStyle(
                      color: _orangeDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  member.$3,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('NIM ${member.$2}'),
              ),
            ),

          const SizedBox(height: 16),
          Center(
            child: Text(
              'Proyek UAS Pengembangan Aplikasi Mobile',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Colors.brown),
            ),
          ),
        ],
      ),
    );
  }
}
