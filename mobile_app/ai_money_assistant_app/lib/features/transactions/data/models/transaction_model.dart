class TransactionModel {
  final int id;
  final int userId;
  final int? categoryId;
  final String type;
  final double amount;
  final String title;
  final String? note;
  final String transactionDate;
  final String inputMethod;
  final String? createdAt;
  final String? updatedAt;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? receiptImageUrl;

  TransactionModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.type,
    required this.amount,
    required this.title,
    this.note,
    required this.transactionDate,
    required this.inputMethod,
    this.createdAt,
    this.updatedAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.receiptImageUrl,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int?,
      type: (json['type'] ?? '').toString(),
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      title: (json['title'] ?? '').toString(),
      note: json['note']?.toString(),
      transactionDate: (json['transaction_date'] ?? '').toString(),
      inputMethod: (json['input_method'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      categoryName: json['category_name']?.toString(),
      categoryIcon: json['category_icon']?.toString(),
      categoryColor: json['category_color']?.toString(),
      receiptImageUrl: json['receipt_image_url']?.toString(),
    );
  }
}