class ReportPresetHelper {
  static String toLabel({
    required String preset,
    required String? fromDate,
    required String? toDate,
  }) {
    final rangeText = rangeLabel(
      fromDate: fromDate,
      toDate: toDate,
    );

    switch (preset) {
      case 'current':
        return rangeText;
      case 'this_week':
        return 'Tuần này ($rangeText)';
      case 'this_month':
        return 'Tháng này ($rangeText)';
      case 'last_month':
        return 'Tháng trước ($rangeText)';
      case 'last_3_months':
        return '3 tháng gần nhất ($rangeText)';
      case 'this_year':
        return 'Năm nay ($rangeText)';
      case 'custom':
        return rangeText;
      default:
        return rangeText;
    }
  }

  static String rangeLabel({
    required String? fromDate,
    required String? toDate,
  }) {
    if (fromDate == null || toDate == null) {
      return 'Không xác định thời gian';
    }

    return 'Từ ngày ${_format(fromDate)} đến ngày ${_format(toDate)}';
  }

  static String _format(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return raw;

    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }
}