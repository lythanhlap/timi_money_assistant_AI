class ReportCashFlowItemModel {
  final String date;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  ReportCashFlowItemModel({
    required this.date,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory ReportCashFlowItemModel.fromJson(Map<String, dynamic> json) {
    return ReportCashFlowItemModel(
      date: (json['date'] ?? '').toString(),
      totalIncome: double.tryParse(json['total_income'].toString()) ?? 0,
      totalExpense: double.tryParse(json['total_expense'].toString()) ?? 0,
      balance: double.tryParse(json['balance'].toString()) ?? 0,
    );
  }
}