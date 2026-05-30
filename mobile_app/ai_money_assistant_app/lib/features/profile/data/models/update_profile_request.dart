class UpdateProfileRequest {
  final String fullName;
  final String? phone;

  UpdateProfileRequest({
    required this.fullName,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phone,
    };
  }
}