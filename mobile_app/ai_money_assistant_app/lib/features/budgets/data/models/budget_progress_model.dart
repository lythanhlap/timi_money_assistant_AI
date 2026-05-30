class BudgetProgressModel {
  final int id;
  final int userId;
  final int categoryId;
  final String categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final double amountLimit;
  final double spentAmount;
  final double remainingAmount;
  final double usedPercentage;
  final String status;
  final String startDate;
  final String endDate;

  BudgetProgressModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.amountLimit,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usedPercentage,
    required this.status,
    required this.startDate,
    required this.endDate,
  });

  factory BudgetProgressModel.fromJson(Map<String, dynamic> json) {
    return BudgetProgressModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int,
      categoryName: (json['category_name'] ?? '').toString(),
      categoryIcon: json['category_icon']?.toString(),
      categoryColor: json['category_color']?.toString(),
      amountLimit: double.tryParse(json['amount_limit'].toString()) ?? 0,
      spentAmount: double.tryParse(json['spent_amount'].toString()) ?? 0,
      remainingAmount: double.tryParse(json['remaining_amount'].toString()) ?? 0,
      usedPercentage: double.tryParse(json['used_percentage'].toString()) ?? 0,
      status: (json['status'] ?? 'safe').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
    );
  }
}