import 'dart:convert';

enum DraftSyncStatus {
  pending('pending'),
  failed('failed');

  const DraftSyncStatus(this.value);

  final String value;

  static DraftSyncStatus fromString(String? raw) {
    if (raw == DraftSyncStatus.failed.value) {
      return DraftSyncStatus.failed;
    }
    return DraftSyncStatus.pending;
  }
}

class DraftListingModel {
  const DraftListingModel({
    required this.localId,
    required this.title,
    required this.price,
    required this.category,
    this.condition = 'Bekas, mulus',
    required this.description,
    this.localImagePaths = const [],
    required this.codLocationName,
    required this.codLat,
    required this.codLng,
    this.syncStatus = DraftSyncStatus.pending,
    this.errorMessage,
    required this.updatedAt,
  });

  final String localId;
  final String title;
  final int price;
  final String category;
  final String condition;
  final String description;
  final List<String> localImagePaths;
  final String codLocationName;
  final double codLat;
  final double codLng;
  final DraftSyncStatus syncStatus;
  final String? errorMessage;
  final DateTime updatedAt;

  bool get isPending => syncStatus == DraftSyncStatus.pending;
  bool get isFailed => syncStatus == DraftSyncStatus.failed;

  factory DraftListingModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['local_image_paths'];
    List<String> imagePaths = const [];
    if (rawImages is String && rawImages.isNotEmpty) {
      final decoded = jsonDecode(rawImages);
      if (decoded is List) {
        imagePaths = decoded.map((item) => item.toString()).toList();
      }
    } else if (rawImages is List) {
      imagePaths = rawImages.map((item) => item.toString()).toList();
    }

    return DraftListingModel(
      localId: json['local_id'] as String,
      title: json['title'] as String,
      price: (json['price'] as num).toInt(),
      category: json['category'] as String,
      condition: (json['condition'] as String?) ?? 'Bekas, mulus',
      description: json['description'] as String,
      localImagePaths: imagePaths,
      codLocationName: json['cod_location_name'] as String,
      codLat: (json['cod_lat'] as num).toDouble(),
      codLng: (json['cod_lng'] as num).toDouble(),
      syncStatus: DraftSyncStatus.fromString(json['sync_status'] as String?),
      errorMessage: json['error_message'] as String?,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'local_id': localId,
      'title': title,
      'price': price,
      'category': category,
      'condition': condition,
      'description': description,
      'local_image_paths': jsonEncode(localImagePaths),
      'cod_location_name': codLocationName,
      'cod_lat': codLat,
      'cod_lng': codLng,
      'sync_status': syncStatus.value,
      'error_message': errorMessage,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  DraftListingModel copyWith({
    String? localId,
    String? title,
    int? price,
    String? category,
    String? condition,
    String? description,
    List<String>? localImagePaths,
    String? codLocationName,
    double? codLat,
    double? codLng,
    DraftSyncStatus? syncStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
    DateTime? updatedAt,
  }) {
    return DraftListingModel(
      localId: localId ?? this.localId,
      title: title ?? this.title,
      price: price ?? this.price,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      localImagePaths: localImagePaths ?? this.localImagePaths,
      codLocationName: codLocationName ?? this.codLocationName,
      codLat: codLat ?? this.codLat,
      codLng: codLng ?? this.codLng,
      syncStatus: syncStatus ?? this.syncStatus,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
