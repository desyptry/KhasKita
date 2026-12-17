import 'package:flutter/material.dart';
import '../models/umkm.dart';

class UmkmCard extends StatelessWidget {
  const UmkmCard({
    super.key,
    required this.umkm,
    required this.onTap,
  });

  final Umkm umkm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(umkm.name),
        subtitle: Text('${umkm.category} • ${umkm.regency}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 18),
            const SizedBox(width: 4),
            Text(umkm.avgRating.toStringAsFixed(1)),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
