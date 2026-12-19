import 'listing_model.dart';

class FavoriteModel {
  final String id;
  final String userId;
  final String listingId;
  final DateTime createdAt;
  final ListingModel? listing;
  final String? sellerName;

  const FavoriteModel({
    required this.id,
    required this.userId,
    required this.listingId,
    required this.createdAt,
    this.listing,
    this.sellerName,
  });

  int? get priceDrop => listing?.priceDrop;

  bool get hasPriceDrop => priceDrop != null;

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'];
    final createdAt = rawCreatedAt is String
        ? DateTime.tryParse(rawCreatedAt) ?? DateTime.now()
        : DateTime.now();

    ListingModel? listing;
    String? sellerName;

    final rawListing = json['listings'];
    if (rawListing is Map) {
      final listingMap = Map<String, dynamic>.from(rawListing);
      listing = ListingModel.fromJson(listingMap);
      final rawProfile = listingMap['profiles'];
      if (rawProfile is Map) {
        final name = (rawProfile['full_name'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          sellerName = name;
        }
      }
    }

    return FavoriteModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      listingId: (json['listing_id'] ?? '').toString(),
      createdAt: createdAt,
      listing: listing,
      sellerName: sellerName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'listing_id': listingId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  FavoriteModel copyWith({
    String? id,
    String? userId,
    String? listingId,
    DateTime? createdAt,
    ListingModel? listing,
    String? sellerName,
  }) {
    return FavoriteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      listingId: listingId ?? this.listingId,
      createdAt: createdAt ?? this.createdAt,
      listing: listing ?? this.listing,
      sellerName: sellerName ?? this.sellerName,
    );
  }
}
