class ReportDailyItemModel {
  final String date;
  final String type;
  final double totalAmount;

  ReportDailyItemModel({
    required this.date,
    required this.type,
    required this.totalAmount,
  });

  factory ReportDailyItemModel.fromJson(Map<String, dynamic> json) {
    return ReportDailyItemModel(
      date: (json['date'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
    );
  }
}