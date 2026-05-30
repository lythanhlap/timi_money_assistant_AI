class DashboardSummaryModel {
  final double totalIncome;
  final double totalExpense;
  final double balance;

  DashboardSummaryModel({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalIncome: double.tryParse(json['total_income'].toString()) ?? 0,
      totalExpense: double.tryParse(json['total_expense'].toString()) ?? 0,
      balance: double.tryParse(json['balance'].toString()) ?? 0,
    );
  }
}