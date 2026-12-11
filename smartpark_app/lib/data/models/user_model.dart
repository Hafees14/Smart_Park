enum UserRole { driver, owner, admin }

UserRole roleFromString(String value) {
  switch (value.toLowerCase()) {
    case 'owner':
      return UserRole.owner;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.driver;
  }
}

/// Mirrors the SRS §5 User table. Note: no password hash, no raw
/// secrets are ever modeled on the client — the client only ever sees
/// what the backend explicitly returns post-authentication.
class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? profileImageUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        role: roleFromString(json['role'] as String),
        profileImageUrl: json['profileImageUrl'] as String?,
        isEmailVerified: json['isEmailVerified'] as bool? ?? false,
        isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'profileImageUrl': profileImageUrl,
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
      };
}
