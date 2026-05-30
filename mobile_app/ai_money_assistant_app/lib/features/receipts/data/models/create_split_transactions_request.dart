class CreateSplitTransactionsRequest {
  final int receiptScanId;
  final List<CreateSplitTransactionItemRequest> transactions;

  CreateSplitTransactionsRequest({
    required this.receiptScanId,
    required this.transactions,
  });

  Map<String, dynamic> toJson() {
    return {
      'receipt_scan_id': receiptScanId,
      'transactions': transactions.map((e) => e.toJson()).toList(),
    };
  }
}

class CreateSplitTransactionItemRequest {
  final int? categoryId;
  final String type;
  final double amount;
  final String title;
  final String? note;
  final String transactionDate;

  CreateSplitTransactionItemRequest({
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.title,
    this.note,
    required this.transactionDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'title': title,
      'note': note,
      'transaction_date': transactionDate,
    };
  }
}