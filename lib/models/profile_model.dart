class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.nim,
    required this.email,
    this.major,
    this.whatsappNumber,
    this.bio,
    this.avatarUrl,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String nim;
  final String email;
  final String? major;
  final String? whatsappNumber;
  final String? bio;
  final String? avatarUrl;
  final DateTime? createdAt;

  String get initial {
    final value = fullName.trim();
    if (value.isEmpty) return 'U';
    return value[0].toUpperCase();
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      nim: json['nim'] as String? ?? '',
      email: json['email'] as String? ?? '',
      major: json['major'] as String?,
      whatsappNumber: json['whatsapp_number'] as String?,
      bio: json['bio'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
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
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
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
