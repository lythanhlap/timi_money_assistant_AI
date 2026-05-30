class ReportByCategoryItemModel {
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double totalAmount;

  ReportByCategoryItemModel({
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.totalAmount,
  });

  factory ReportByCategoryItemModel.fromJson(Map<String, dynamic> json) {
    return ReportByCategoryItemModel(
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name']?.toString(),
      categoryIcon: json['category_icon']?.toString(),
      categoryColor: json['category_color']?.toString(),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
    );
  }
}