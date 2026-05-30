class UpdateBudgetRequest {
  final int categoryId;
  final double amountLimit;
  final String startDate;
  final String endDate;

  UpdateBudgetRequest({
    required this.categoryId,
    required this.amountLimit,
    required this.startDate,
    required this.endDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'amount_limit': amountLimit,
      'start_date': startDate,
      'end_date': endDate,
    };
  }
}