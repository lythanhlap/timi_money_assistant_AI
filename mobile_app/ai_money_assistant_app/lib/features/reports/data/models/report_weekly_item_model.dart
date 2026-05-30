class ReportWeeklyItemModel {
  final int year;
  final int week;
  final String type;
  final double totalAmount;

  ReportWeeklyItemModel({
    required this.year,
    required this.week,
    required this.type,
    required this.totalAmount,
  });

  factory ReportWeeklyItemModel.fromJson(Map<String, dynamic> json) {
    return ReportWeeklyItemModel(
      year: json['year'] as int,
      week: json['week'] as int,
      type: (json['type'] ?? '').toString(),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
    );
  }
}