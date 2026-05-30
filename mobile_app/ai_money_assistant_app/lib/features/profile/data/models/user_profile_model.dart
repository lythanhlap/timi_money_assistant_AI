class UserProfileModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatar;
  final String? createdAt;
  final String? updatedAt;
  final bool isGoogleAccount;

  UserProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.isGoogleAccount,
    this.phone,
    this.avatar,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as int,
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      avatar: json['avatar']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      isGoogleAccount: json['is_google_account'] == true,
    );
  }
}