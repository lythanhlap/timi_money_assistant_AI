class ReportQuery {
  final String? fromDate;
  final String? toDate;
  final int? year;
  final String type;
  final String preset;

  const ReportQuery({
    this.fromDate,
    this.toDate,
    this.year,
    this.type = 'expense',
    this.preset = 'this_month',
  });

  factory ReportQuery.initial() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);

    String two(int n) => n.toString().padLeft(2, '0');

    return ReportQuery(
      fromDate: '${firstDay.year}-${two(firstDay.month)}-${two(firstDay.day)}',
      toDate: '${lastDay.year}-${two(lastDay.month)}-${two(lastDay.day)}',
      year: now.year,
      type: 'expense',
      preset: 'this_month',
    );
  }

  ReportQuery copyWith({
    String? fromDate,
    String? toDate,
    int? year,
    String? type,
    String? preset,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return ReportQuery(
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      year: year ?? this.year,
      type: type ?? this.type,
      preset: preset ?? this.preset,
    );
  }
}