// class ReceiptAiResultModel {
//   final String? merchantName;
//   final double totalAmount;
//   final List<ReceiptSplitItemModel> splitItems;
//
//   ReceiptAiResultModel({
//     this.merchantName,
//     required this.totalAmount,
//     required this.splitItems,
//   });
//
//   factory ReceiptAiResultModel.fromJson(Map<String, dynamic> json) {
//     return ReceiptAiResultModel(
//       merchantName: json['merchant_name']?.toString(),
//       totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
//       splitItems: ((json['split_items'] ?? []) as List<dynamic>)
//           .map(
//             (e) => ReceiptSplitItemModel.fromJson(e as Map<String, dynamic>),
//       )
//           .toList(),
//     );
//   }
// }

class ReceiptAiResultModel {
  final String? merchantName;
  final double totalAmount;
  final String? transactionDate;
  final List<ReceiptSplitItemModel> splitItems;

  ReceiptAiResultModel({
    this.merchantName,
    required this.totalAmount,
    this.transactionDate,
    required this.splitItems,
  });

  factory ReceiptAiResultModel.fromJson(Map<String, dynamic> json) {
    final rawSplitItems = json['split_items'];

    final List<ReceiptSplitItemModel> parsedItems;

    if (rawSplitItems is List) {
      parsedItems = rawSplitItems
          .map((e) => ReceiptSplitItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      parsedItems = [
        ReceiptSplitItemModel(
          amount: double.tryParse(json['total_amount'].toString()) ?? 0,
          suggestedType: (json['suggested_type'] ?? 'expense').toString(),
          suggestedCategoryName:
          (json['suggested_category_name'] ?? 'Hóa đơn').toString(),
          suggestedTitle:
          (json['suggested_title'] ?? 'Chi tiêu từ hóa đơn').toString(),
          note: json['note']?.toString(),
        ),
      ];
    }

    return ReceiptAiResultModel(
      merchantName: json['merchant_name']?.toString(),
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0,
      transactionDate: json['transaction_date']?.toString(),
      splitItems: parsedItems,
    );
  }
}

class ReceiptSplitItemModel {
  final double amount;
  final String suggestedType;
  final String suggestedCategoryName;
  final String suggestedTitle;
  final String? note;

  ReceiptSplitItemModel({
    required this.amount,
    required this.suggestedType,
    required this.suggestedCategoryName,
    required this.suggestedTitle,
    this.note,
  });

  factory ReceiptSplitItemModel.fromJson(Map<String, dynamic> json) {
    return ReceiptSplitItemModel(
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      suggestedType: (json['suggested_type'] ?? 'expense').toString(),
      suggestedCategoryName:
      (json['suggested_category_name'] ?? '').toString(),
      suggestedTitle: (json['suggested_title'] ?? 'Chi tiêu từ hóa đơn')
          .toString(),
      note: json['note']?.toString(),
    );
  }
}

