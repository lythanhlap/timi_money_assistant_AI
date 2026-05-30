import 'voice_ai_result_model.dart';

class VoiceInputModel {
  final int id;
  final int? userId;
  final int? transactionId;
  final String? audioUrl;
  final String? transcript;
  final VoiceAiResultModel? aiResult;
  final String? createdAt;

  final String? transactionTitle;
  final double? transactionAmount;
  final String? transactionType;
  final String? transactionDate;

  const VoiceInputModel({
    required this.id,
    this.userId,
    this.transactionId,
    this.audioUrl,
    this.transcript,
    this.aiResult,
    this.createdAt,
    this.transactionTitle,
    this.transactionAmount,
    this.transactionType,
    this.transactionDate,
  });

  factory VoiceInputModel.fromJson(Map<String, dynamic> json) {
    final rawAi = json['ai_result'];

    return VoiceInputModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: json['user_id'] == null
          ? null
          : int.tryParse(json['user_id'].toString()),
      transactionId: json['transaction_id'] == null
          ? null
          : int.tryParse(json['transaction_id'].toString()),
      audioUrl: json['audio_url']?.toString(),
      transcript: json['transcript']?.toString(),
      aiResult: rawAi is Map<String, dynamic>
          ? VoiceAiResultModel.fromJson(rawAi)
          : null,
      createdAt: json['created_at']?.toString(),
      transactionTitle: json['transaction_title']?.toString(),
      transactionAmount: json['transaction_amount'] == null
          ? null
          : _toDouble(json['transaction_amount']),
      transactionType: json['transaction_type']?.toString(),
      transactionDate: json['transaction_date']?.toString(),
    );
  }

  VoiceInputModel copyWith({
    int? id,
    int? userId,
    int? transactionId,
    String? audioUrl,
    String? transcript,
    VoiceAiResultModel? aiResult,
    String? createdAt,
    String? transactionTitle,
    double? transactionAmount,
    String? transactionType,
    String? transactionDate,
  }) {
    return VoiceInputModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      transactionId: transactionId ?? this.transactionId,
      audioUrl: audioUrl ?? this.audioUrl,
      transcript: transcript ?? this.transcript,
      aiResult: aiResult ?? this.aiResult,
      createdAt: createdAt ?? this.createdAt,
      transactionTitle: transactionTitle ?? this.transactionTitle,
      transactionAmount: transactionAmount ?? this.transactionAmount,
      transactionType: transactionType ?? this.transactionType,
      transactionDate: transactionDate ?? this.transactionDate,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
