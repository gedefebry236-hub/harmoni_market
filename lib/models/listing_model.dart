class ListingModel {
  final String id;
  final String sellerId;
  final String title;
  final int price;
  final int? previousPrice;
  final String category;
  final String condition;
  final String description;
  final List<String> imageUrls;
  final String codLocationName;
  final double codLat;
  final double codLng;
  final String status;
  final int viewsCount;
  final DateTime createdAt;

  const ListingModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    this.previousPrice,
    required this.category,
    required this.condition,
    required this.description,
    required this.imageUrls,
    required this.codLocationName,
    required this.codLat,
    required this.codLng,
    this.status = 'active',
    this.viewsCount = 0,
    required this.createdAt,
  });

  bool get isSold => status.toLowerCase() == 'sold';

  bool get isActive => !isSold;

  int? get priceDrop {
    if (previousPrice != null && previousPrice! > price) {
      return previousPrice! - price;
    }
    return null;
  }

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['image_urls'];
    final imageUrls = rawImages is List
        ? rawImages.map((e) => e.toString()).toList()
        : <String>[];

    final rawCreatedAt = json['created_at'];
    final createdAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt) ?? DateTime.now()
        : DateTime.now();

    return ListingModel(
      id: (json['id'] ?? '').toString(),
      sellerId: (json['seller_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      previousPrice: (json['previous_price'] as num?)?.toInt(),
      category: (json['category'] ?? 'Lainnya').toString(),
      condition: (json['condition'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrls: imageUrls,
      codLocationName: (json['cod_location_name'] ?? '').toString(),
      codLat: (json['cod_lat'] as num?)?.toDouble() ?? 0,
      codLng: (json['cod_lng'] as num?)?.toDouble() ?? 0,
      status: (json['status'] ?? 'active').toString(),
      viewsCount: (json['views_count'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'title': title,
      'price': price,
      'previous_price': previousPrice,
      'category': category,
      'condition': condition,
      'description': description,
      'image_urls': imageUrls,
      'cod_location_name': codLocationName,
      'cod_lat': codLat,
      'cod_lng': codLng,
      'status': status,
      'views_count': viewsCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ListingModel copyWith({
    String? id,
    String? sellerId,
    String? title,
    int? price,
    int? previousPrice,
    String? category,
    String? condition,
    String? description,
    List<String>? imageUrls,
    String? codLocationName,
    double? codLat,
    double? codLng,
    String? status,
    int? viewsCount,
    DateTime? createdAt,
  }) {
    return ListingModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      title: title ?? this.title,
      price: price ?? this.price,
      previousPrice: previousPrice ?? this.previousPrice,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      codLocationName: codLocationName ?? this.codLocationName,
      codLat: codLat ?? this.codLat,
      codLng: codLng ?? this.codLng,
      status: status ?? this.status,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
