class TransactionFilter {
  final String? type;
  final int? categoryId;
  final String? fromDate;
  final String? toDate;

  const TransactionFilter({
    this.type,
    this.categoryId,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toQuery() {
    return {
      if (type != null && type!.isNotEmpty) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (fromDate != null && fromDate!.isNotEmpty) 'from_date': fromDate,
      if (toDate != null && toDate!.isNotEmpty) 'to_date': toDate,
    };
  }

  TransactionFilter copyWith({
    String? type,
    int? categoryId,
    String? fromDate,
    String? toDate,
    bool clearCategoryId = false,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return TransactionFilter(
      type: type ?? this.type,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
    );
  }

  factory TransactionFilter.initial() => const TransactionFilter();
}