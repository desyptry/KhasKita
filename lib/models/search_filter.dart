class SearchFilter {
  const SearchFilter({
    this.address,
    this.menu,
    this.minRating,
    this.minPrice,
    this.maxPrice,
  });

  final String? address;
  final String? menu;
  final double? minRating;
  final int? minPrice;
  final int? maxPrice;
}
