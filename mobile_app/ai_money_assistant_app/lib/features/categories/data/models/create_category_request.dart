class CreateCategoryRequest {
  final String name;
  final String type;
  final String? icon;
  final String? color;

  CreateCategoryRequest({
    required this.name,
    required this.type,
    this.icon,
    this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
    };
  }
}