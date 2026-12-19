class ProfileModel {
  final String id;
  final String fullName;
  final String nim;
  final String email;
  final String? major;
  final String? whatsappNumber;
  final String? bio;
  final String? avatarUrl;
  final DateTime createdAt;

  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.nim,
    required this.email,
    this.major,
    this.whatsappNumber,
    this.bio,
    this.avatarUrl,
    required this.createdAt,
  });

  String get initial {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] as String?;
    return ProfileModel(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      nim: json['nim'] as String? ?? '',
      email: json['email'] as String? ?? '',
      major: json['major'] as String?,
      whatsappNumber: json['whatsapp_number'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: rawCreatedAt != null
          ? (DateTime.tryParse(rawCreatedAt)?.toLocal() ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'nim': nim,
      'email': email,
      'major': major,
      'whatsapp_number': whatsappNumber,
      'bio': bio,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  ProfileModel copyWith({
    String? id,
    String? fullName,
    String? nim,
    String? email,
    String? major,
    String? whatsappNumber,
    String? bio,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      major: major ?? this.major,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
