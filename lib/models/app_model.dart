class AppModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String discoveryCode;
  final double rating;
  final int reviewCount;
  final String fileSize;
  final String version;
  final String publisher;
  final List<String> features;
  final List<String> screenshots;
  final String playStoreUrl;
  final bool isFeatured;
  final bool isTrending;

  const AppModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.discoveryCode,
    required this.rating,
    required this.reviewCount,
    required this.fileSize,
    required this.version,
    required this.publisher,
    required this.features,
    required this.screenshots,
    required this.playStoreUrl,
    this.isFeatured = false,
    this.isTrending = false,
  });
}
