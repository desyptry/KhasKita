class Review {
  const Review({
    required this.id,
    required this.umkmId,
    required this.umkmName,
    required this.userName,
    required this.comment,
    required this.rating,
    required this.createdAt,
  });

  final String id;
  final String umkmId;
  final String umkmName;
  final String userName;
  final String comment;
  final int rating;
  final DateTime createdAt;
}
