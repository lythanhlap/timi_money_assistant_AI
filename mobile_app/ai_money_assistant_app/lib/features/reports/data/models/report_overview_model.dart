class ReportOverviewModel {
  final String fromDate;
  final String toDate;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  ReportOverviewModel({
    required this.fromDate,
    required this.toDate,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });

  factory ReportOverviewModel.fromJson(Map<String, dynamic> json) {
    return ReportOverviewModel(
      fromDate: (json['from_date'] ?? '').toString(),
      toDate: (json['to_date'] ?? '').toString(),
      totalIncome: double.tryParse(json['total_income'].toString()) ?? 0,
      totalExpense: double.tryParse(json['total_expense'].toString()) ?? 0,
      balance: double.tryParse(json['balance'].toString()) ?? 0,
    );
  }
}