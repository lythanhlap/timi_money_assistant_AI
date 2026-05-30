class BudgetOverviewModel {
  final String fromDate;
  final String toDate;
  final double totalLimit;
  final double totalSpent;
  final double remainingAmount;
  final double usedPercentage;
  final String status;
  final int warningCount;
  final int exceededCount;
  final List<BudgetOverviewItemModel> items;

  BudgetOverviewModel({
    required this.fromDate,
    required this.toDate,
    required this.totalLimit,
    required this.totalSpent,
    required this.remainingAmount,
    required this.usedPercentage,
    required this.status,
    required this.warningCount,
    required this.exceededCount,
    required this.items,
  });

  factory BudgetOverviewModel.fromJson(Map<String, dynamic> json) {
    return BudgetOverviewModel(
      fromDate: (json['from_date'] ?? '').toString(),
      toDate: (json['to_date'] ?? '').toString(),
      totalLimit: double.tryParse(json['total_limit'].toString()) ?? 0,
      totalSpent: double.tryParse(json['total_spent'].toString()) ?? 0,
      remainingAmount:
      double.tryParse(json['remaining_amount'].toString()) ?? 0,
      usedPercentage:
      double.tryParse(json['used_percentage'].toString()) ?? 0,
      status: (json['status'] ?? 'safe').toString(),
      warningCount: int.tryParse(json['warning_count'].toString()) ?? 0,
      exceededCount: int.tryParse(json['exceeded_count'].toString()) ?? 0,
      items: ((json['items'] ?? []) as List<dynamic>)
          .map(
            (e) => BudgetOverviewItemModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}

class BudgetOverviewItemModel {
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
  final String effectiveStartDate;
  final String effectiveEndDate;

  BudgetOverviewItemModel({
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
    required this.effectiveStartDate,
    required this.effectiveEndDate,
  });

  factory BudgetOverviewItemModel.fromJson(Map<String, dynamic> json) {
    return BudgetOverviewItemModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int,
      categoryName: (json['category_name'] ?? '').toString(),
      categoryIcon: json['category_icon']?.toString(),
      categoryColor: json['category_color']?.toString(),
      amountLimit: double.tryParse(json['amount_limit'].toString()) ?? 0,
      spentAmount: double.tryParse(json['spent_amount'].toString()) ?? 0,
      remainingAmount:
      double.tryParse(json['remaining_amount'].toString()) ?? 0,
      usedPercentage:
      double.tryParse(json['used_percentage'].toString()) ?? 0,
      status: (json['status'] ?? 'safe').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      effectiveStartDate: (json['effective_start_date'] ?? '').toString(),
      effectiveEndDate: (json['effective_end_date'] ?? '').toString(),
    );
  }
}