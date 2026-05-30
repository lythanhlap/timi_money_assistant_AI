class CreateVoiceTransactionRequest {
  final int voiceInputId;
  final int? categoryId;
  final String type;
  final double amount;
  final String title;
  final String? note;
  final String transactionDate;

  const CreateVoiceTransactionRequest({
    required this.voiceInputId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.title,
    this.note,
    required this.transactionDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'voice_input_id': voiceInputId,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'title': title,
      'note': note,
      'transaction_date': transactionDate,
    };
  }
}
