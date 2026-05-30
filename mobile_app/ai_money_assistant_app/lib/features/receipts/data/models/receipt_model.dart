import 'receipt_ai_result_model.dart';

class ReceiptModel {
  final int id;
  final int userId;
  final int? transactionId;
  final String imageUrl;
  final String? extractedText;
  final ReceiptAiResultModel? aiResult;
  final String? createdAt;

  ReceiptModel({
    required this.id,
    required this.userId,
    this.transactionId,
    required this.imageUrl,
    this.extractedText,
    this.aiResult,
    this.createdAt,
  });

  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    ReceiptAiResultModel? parsedAi;

    final rawAi = json['ai_result'];
    if (rawAi is Map<String, dynamic>) {
      parsedAi = ReceiptAiResultModel.fromJson(rawAi);
    }

    return ReceiptModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      transactionId: json['transaction_id'] as int?,
      imageUrl: (json['image_url'] ?? '').toString(),
      extractedText: json['extracted_text']?.toString(),
      aiResult: parsedAi,
      createdAt: json['created_at']?.toString(),
    );
  }
}