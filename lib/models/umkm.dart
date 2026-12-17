import 'product.dart';

class Umkm {
  const Umkm({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.category,
    required this.description,
    required this.address,
    required this.regency,
    this.avgRating = 0.0,
    this.reviewCount = 0,
    this.products = const [],
  });

  final String id;
  final String ownerId;
  final String name;
  final String category;
  final String description;
  final String address;
  final String regency;
  final double avgRating;
  final int reviewCount;
  final List<Product> products;
}
