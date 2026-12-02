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

  factory AppModel.fromMap(String docId, Map<String, dynamic> data) {
    if (docId.trim().isEmpty) {
      throw const FormatException('Document ID cannot be empty');
    }

    // Strict validation of required fields
    final name = data['name'];
    if (name is! String || name.trim().isEmpty) {
      throw FormatException(
        'Invalid or missing required field "name" in doc $docId',
      );
    }

    final description = data['description'];
    if (description is! String || description.trim().isEmpty) {
      throw FormatException(
        'Invalid or missing required field "description" in doc $docId',
      );
    }

    final category = data['category'];
    if (category is! String || category.trim().isEmpty) {
      throw FormatException(
        'Invalid or missing required field "category" in doc $docId',
      );
    }

    final rawCode = data['discoveryCode'];
    if (rawCode is! String || rawCode.trim().isEmpty) {
      throw FormatException(
        'Invalid or missing required field "discoveryCode" in doc $docId',
      );
    }
    final discoveryCode = rawCode.trim().toUpperCase();

    // Element type validation for List fields
    final rawFeatures = data['features'];
    final List<String> features = [];
    if (rawFeatures != null) {
      if (rawFeatures is! List) {
        throw FormatException('Field "features" must be a List in doc $docId');
      }
      for (final item in rawFeatures) {
        if (item is! String) {
          throw FormatException(
            'Field "features" contains non-string element in doc $docId',
          );
        }
        features.add(item);
      }
    }

    final rawScreenshots = data['screenshots'];
    final List<String> screenshots = [];
    if (rawScreenshots != null) {
      if (rawScreenshots is! List) {
        throw FormatException(
          'Field "screenshots" must be a List in doc $docId',
        );
      }
      for (final item in rawScreenshots) {
        if (item is! String) {
          throw FormatException(
            'Field "screenshots" contains non-string element in doc $docId',
          );
        }
        screenshots.add(item);
      }
    }

    // Optional field deserialization with documented defaults
    final rawRating = data['rating'];
    final double rating = (rawRating is num) ? rawRating.toDouble() : 0.0;

    final rawReviews = data['reviewCount'];
    final int reviewCount = (rawReviews is num) ? rawReviews.toInt() : 0;

    final fileSize = (data['fileSize'] is String)
        ? data['fileSize'] as String
        : '-- MB';
    final version = (data['version'] is String)
        ? data['version'] as String
        : '1.0.0';
    final publisher = (data['publisher'] is String)
        ? data['publisher'] as String
        : 'Zeman Tech';
    final playStoreUrl = (data['playStoreUrl'] is String)
        ? data['playStoreUrl'] as String
        : '';
    final isFeatured = (data['isFeatured'] is bool)
        ? data['isFeatured'] as bool
        : false;
    final isTrending = (data['isTrending'] is bool)
        ? data['isTrending'] as bool
        : false;

    return AppModel(
      id: docId,
      name: name,
      description: description,
      category: category,
      discoveryCode: discoveryCode,
      rating: rating,
      reviewCount: reviewCount,
      fileSize: fileSize,
      version: version,
      publisher: publisher,
      features: features,
      screenshots: screenshots,
      playStoreUrl: playStoreUrl,
      isFeatured: isFeatured,
      isTrending: isTrending,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'discoveryCode': discoveryCode,
      'rating': rating,
      'reviewCount': reviewCount,
      'fileSize': fileSize,
      'version': version,
      'publisher': publisher,
      'features': features,
      'screenshots': screenshots,
      'playStoreUrl': playStoreUrl,
      'isFeatured': isFeatured,
      'isTrending': isTrending,
    };
  }
}
