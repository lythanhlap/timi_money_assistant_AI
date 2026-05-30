class CategoryModel {
  final int id;
  final int? userId;
  final String name;
  final String type;
  final String? icon;
  final String? color;
  final String? createdAt;

  CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      userId: json['user_id'] as int?,
      name: (json['name'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      icon: json['icon']?.toString(),
      color: json['color']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}