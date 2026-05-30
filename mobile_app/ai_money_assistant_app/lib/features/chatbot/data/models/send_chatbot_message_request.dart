class SendChatbotMessageRequest {
  final String message;
  final String source;

  const SendChatbotMessageRequest({
    required this.message,
    this.source = 'chatbot',
  });

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'source': source,
    };
  }
}
