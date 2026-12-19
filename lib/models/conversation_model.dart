class ConversationModel {
  final String id;
  final String listingId;
  final String buyerId;
  final String sellerId;
  final String opponentId;
  final String opponentName;
  final String? opponentAvatarUrl;
  final String? listingTitle;
  final int? listingPrice;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime createdAt;

  const ConversationModel({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.sellerId,
    required this.opponentId,
    required this.opponentName,
    this.opponentAvatarUrl,
    this.listingTitle,
    this.listingPrice,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    required this.createdAt,
  });

  String get opponentInitial {
    final trimmed = opponentName.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  DateTime get sortTimestamp => lastMessageAt ?? createdAt;

  factory ConversationModel.fromJson(
    Map<String, dynamic> json, {
    required String currentUserId,
    int? unreadCountOverride,
  }) {
    final buyerId = json['buyer_id'] as String? ?? '';
    final sellerId = json['seller_id'] as String? ?? '';
    final isBuyer = currentUserId == buyerId;

    final buyerProfile = json['buyer'] as Map<String, dynamic>?;
    final sellerProfile = json['seller'] as Map<String, dynamic>?;
    final opponentProfile = isBuyer ? sellerProfile : buyerProfile;
    final listing = json['listing'] as Map<String, dynamic>?;

    final opponentId =
        json['opponent_id'] as String? ??
        opponentProfile?['id'] as String? ??
        (isBuyer ? sellerId : buyerId);

    final opponentName =
        json['opponent_name'] as String? ??
        opponentProfile?['full_name'] as String? ??
        'Pengguna';

    final opponentAvatarUrl =
        json['opponent_avatar_url'] as String? ??
        opponentProfile?['avatar_url'] as String?;

    final rawLastMessageAt = json['last_message_at'] as String?;
    final rawCreatedAt = json['created_at'] as String?;

    return ConversationModel(
      id: json['id'] as String? ?? '',
      listingId: json['listing_id'] as String? ?? '',
      buyerId: buyerId,
      sellerId: sellerId,
      opponentId: opponentId,
      opponentName: opponentName,
      opponentAvatarUrl: opponentAvatarUrl,
      listingTitle:
          json['listing_title'] as String? ?? listing?['title'] as String?,
      listingPrice:
          (json['listing_price'] as num?)?.toInt() ??
          (listing?['price'] as num?)?.toInt(),
      lastMessage: json['last_message'] as String?,
      lastMessageAt: rawLastMessageAt != null
          ? DateTime.tryParse(rawLastMessageAt)?.toLocal()
          : null,
      unreadCount:
          unreadCountOverride ?? (json['unread_count'] as num?)?.toInt() ?? 0,
      createdAt: rawCreatedAt != null
          ? (DateTime.tryParse(rawCreatedAt)?.toLocal() ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'listing_id': listingId,
      'buyer_id': buyerId,
      'seller_id': sellerId,
      'opponent_id': opponentId,
      'opponent_name': opponentName,
      'opponent_avatar_url': opponentAvatarUrl,
      'listing_title': listingTitle,
      'listing_price': listingPrice,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toUtc().toIso8601String(),
      'unread_count': unreadCount,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  ConversationModel copyWith({
    String? id,
    String? listingId,
    String? buyerId,
    String? sellerId,
    String? opponentId,
    String? opponentName,
    String? opponentAvatarUrl,
    String? listingTitle,
    int? listingPrice,
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    DateTime? createdAt,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      buyerId: buyerId ?? this.buyerId,
      sellerId: sellerId ?? this.sellerId,
      opponentId: opponentId ?? this.opponentId,
      opponentName: opponentName ?? this.opponentName,
      opponentAvatarUrl: opponentAvatarUrl ?? this.opponentAvatarUrl,
      listingTitle: listingTitle ?? this.listingTitle,
      listingPrice: listingPrice ?? this.listingPrice,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
