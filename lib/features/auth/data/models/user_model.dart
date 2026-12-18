/// Data akun & profil user Aftertix.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.username,
    this.role = 'user',
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String? username;
  final String role;
  final DateTime createdAt;

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return email.split('@').first;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'A';
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawAvatar = (json['avatar_url'] as String?)?.trim();
    final rawUsername = (json['username'] as String?)?.trim();

    DateTime createdAt = DateTime.now();
    final rawCreated = json['created_at'];
    if (rawCreated is String && rawCreated.isNotEmpty) {
      createdAt = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else if (json['iat'] is num) {
      createdAt = DateTime.fromMillisecondsSinceEpoch((json['iat'] as num).toInt() * 1000);
    }

    return UserModel(
      id: (json['id'] ?? json['user_id'] ?? '').toString(),
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      phone: ((json['phone'] ?? json['phone_number']) as String?)?.trim() ?? '',
      avatarUrl: (rawAvatar != null && rawAvatar.isNotEmpty) ? rawAvatar : null,
      username: (rawUsername != null && rawUsername.isNotEmpty) ? rawUsername : null,
      role: (json['role'] as String?)?.trim().isNotEmpty == true ? json['role'] as String : 'user',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
        'username': username,
        'role': role,
        'created_at': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    String? username,
    String? role,
    DateTime? createdAt,
  }) =>
      UserModel(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email,
        phone: phone ?? this.phone,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        username: username ?? this.username,
        role: role ?? this.role,
        createdAt: createdAt ?? this.createdAt,
      );
}
