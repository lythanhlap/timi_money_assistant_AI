class CreateTransactionRequest {
  final int? categoryId;
  final String type;
  final double amount;
  final String title;
  final String? note;
  final String transactionDate;
  final String inputMethod;

  CreateTransactionRequest({
    this.categoryId,
    required this.type,
    required this.amount,
    required this.title,
    this.note,
    required this.transactionDate,
    this.inputMethod = 'manual',
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'title': title,
      'note': note,
      'transaction_date': transactionDate,
      'input_method': inputMethod,
    };
  }
}