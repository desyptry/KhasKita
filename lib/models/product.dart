class Product {
  const Product({
    required this.id,
    required this.umkmId,
    required this.umkmName,
    required this.name,
    required this.price,
    this.promoPrice,
    this.imageUrl,
    required this.isKhas,
  });

  final String id;
  final String umkmId;
  final String umkmName;
  final String name;
  final int price;
  final int? promoPrice;
  final String? imageUrl;
  final bool isKhas;
}
