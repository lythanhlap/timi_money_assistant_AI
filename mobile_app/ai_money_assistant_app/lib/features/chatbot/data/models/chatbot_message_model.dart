class ChatbotMessageModel {
  final int id;
  final int userId;
  final String role;
  final String content;
  final Map<String, dynamic>? metadata;
  final String? createdAt;

  const ChatbotMessageModel({
    required this.id,
    required this.userId,
    required this.role,
    required this.content,
    this.metadata,
    this.createdAt,
  });

  bool get isUser => role == 'user';

  List<Map<String, dynamic>> get cards {
    final raw = metadata?['cards'];
    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  List<String> get suggestions {
    final raw = metadata?['suggestions'];
    if (raw is! List) return [];

    return raw.map((e) => e.toString()).toList();
  }

  factory ChatbotMessageModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? parsedMetadata;

    if (json['metadata'] is Map) {
      parsedMetadata = Map<String, dynamic>.from(json['metadata'] as Map);
    }

    return ChatbotMessageModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      role: json['role']?.toString() ?? 'assistant',
      content: json['content']?.toString() ?? '',
      metadata: parsedMetadata,
      createdAt: json['created_at']?.toString(),
    );
  }
}
