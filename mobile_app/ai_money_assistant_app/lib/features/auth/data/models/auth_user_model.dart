class AuthUserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatar;

  AuthUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatar,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as int,
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      avatar: json['avatar']?.toString(),
    );
  }
}