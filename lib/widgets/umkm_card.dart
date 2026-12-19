import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/umkm.dart';

class UmkmCard extends StatelessWidget {
  const UmkmCard({
    super.key,
    required this.umkm,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final Umkm umkm;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          umkm.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text('${umkm.category} • ${umkm.regency}'),
                        Text(umkm.address),
                      ],
                    ),
                  ),
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(umkm.avgRating.toStringAsFixed(1)),
                  IconButton(
                    tooltip: isFavorite
                        ? 'Hapus dari favorit'
                        : 'Tambahkan ke favorit',
                    onPressed: onFavoriteTap,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null,
                    ),
                  ),
                ],
              ),
              if (umkm.products.isNotEmpty) ...[
                const Divider(height: 20),
                for (var index = 0; index < umkm.products.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  _ProductListTile(product: umkm.products[index]),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final promoPrice = product.promoPrice;

    return Row(
      children: [
        _ProductImage(imageUrl: product.imageUrl),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 3),
              if (promoPrice == null)
                Text('Rp ${product.price}')
              else
                Row(
                  children: [
                    Text(
                      'Rp ${product.price}',
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rp $promoPrice',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return const SizedBox(
        width: 56,
        height: 56,
        child: Icon(Icons.storefront_outlined, size: 28),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          width: 56,
          height: 56,
          child: Icon(Icons.broken_image_outlined, size: 28),
        ),
      ),
    );
  }
}
