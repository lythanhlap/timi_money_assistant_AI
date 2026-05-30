class ReportMonthlyItemModel {
  final int month;
  final String type;
  final double totalAmount;

  ReportMonthlyItemModel({
    required this.month,
    required this.type,
    required this.totalAmount,
  });

  factory ReportMonthlyItemModel.fromJson(Map<String, dynamic> json) {
    return ReportMonthlyItemModel(
      month: json['month'] as int,
      type: (json['type'] ?? '').toString(),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
    );
  }
}