class ReportTimePreset {
  final String id;
  final String label;

  const ReportTimePreset({
    required this.id,
    required this.label,
  });

  static const thisWeek = ReportTimePreset(
    id: 'this_week',
    label: 'Tuần này',
  );

  static const thisMonth = ReportTimePreset(
    id: 'this_month',
    label: 'Tháng này',
  );

  static const lastMonth = ReportTimePreset(
    id: 'last_month',
    label: 'Tháng trước',
  );

  static const last3Months = ReportTimePreset(
    id: 'last_3_months',
    label: '3 tháng gần nhất',
  );

  static const thisYear = ReportTimePreset(
    id: 'this_year',
    label: 'Năm nay',
  );

  static const custom = ReportTimePreset(
    id: 'custom',
    label: 'Tùy chọn',
  );

  static const all = [
    thisWeek,
    thisMonth,
    lastMonth,
    last3Months,
    thisYear,
    custom,
  ];
}