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
    final product = _featuredProduct;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _ProductImage(imageUrl: product?.imageUrl),
              const SizedBox(width: 12),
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
                    if (product != null) ...[
                      const SizedBox(height: 4),
                      Text(product.name),
                      _priceText(product),
                    ],
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(umkm.avgRating.toStringAsFixed(1)),
                    ],
                  ),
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
            ],
          ),
        ),
      ),
    );
  }

  Product? get _featuredProduct {
    for (final product in umkm.products) {
      if (product.isKhas) return product;
    }
    return null;
  }

  Widget _priceText(Product product) {
    final promoPrice = product.promoPrice;
    if (promoPrice == null) {
      return Text('Rp ${product.price}');
    }

    return Row(
      children: [
        Text(
          'Rp ${product.price}',
          style: const TextStyle(decoration: TextDecoration.lineThrough),
        ),
        const SizedBox(width: 8),
        Text(
          'Rp $promoPrice',
          style: const TextStyle(fontWeight: FontWeight.bold),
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
        width: 72,
        height: 72,
        child: Icon(Icons.storefront_outlined, size: 36),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          width: 72,
          height: 72,
          child: Icon(Icons.broken_image_outlined, size: 36),
        ),
      ),
    );
  }
}
