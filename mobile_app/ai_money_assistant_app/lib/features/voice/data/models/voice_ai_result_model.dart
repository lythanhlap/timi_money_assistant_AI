class VoiceAiResultModel {
  final double amount;
  final String suggestedType;
  final String suggestedCategoryName;
  final String suggestedTitle;
  final String? note;
  final String? transactionDate;

  const VoiceAiResultModel({
    required this.amount,
    required this.suggestedType,
    required this.suggestedCategoryName,
    required this.suggestedTitle,
    this.note,
    this.transactionDate,
  });

  factory VoiceAiResultModel.fromJson(Map<String, dynamic> json) {
    return VoiceAiResultModel(
      amount: _toDouble(json['amount']),
      suggestedType: json['suggested_type']?.toString() ?? 'expense',
      suggestedCategoryName:
          json['suggested_category_name']?.toString() ?? 'Unknown',
      suggestedTitle:
          json['suggested_title']?.toString() ?? 'Giao dịch giọng nói',
      note: json['note']?.toString(),
      transactionDate: json['transaction_date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'suggested_type': suggestedType,
      'suggested_category_name': suggestedCategoryName,
      'suggested_title': suggestedTitle,
      'note': note,
      'transaction_date': transactionDate,
    };
  }

  VoiceAiResultModel copyWith({
    double? amount,
    String? suggestedType,
    String? suggestedCategoryName,
    String? suggestedTitle,
    String? note,
    String? transactionDate,
  }) {
    return VoiceAiResultModel(
      amount: amount ?? this.amount,
      suggestedType: suggestedType ?? this.suggestedType,
      suggestedCategoryName:
          suggestedCategoryName ?? this.suggestedCategoryName,
      suggestedTitle: suggestedTitle ?? this.suggestedTitle,
      note: note,
      transactionDate: transactionDate ?? this.transactionDate,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
