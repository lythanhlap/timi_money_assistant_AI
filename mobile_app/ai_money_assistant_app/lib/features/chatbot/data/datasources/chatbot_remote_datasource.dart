import 'package:dio/dio.dart';

import '../models/chatbot_message_model.dart';
import '../models/send_chatbot_message_request.dart';

class ChatbotRemoteDataSource {
  final Dio dio;

  const ChatbotRemoteDataSource(this.dio);

  Future<List<ChatbotMessageModel>> getMessages({int limit = 50}) async {
    final response = await dio.get(
      '/chatbot/messages',
      queryParameters: {'limit': limit},
    );

    final data = response.data['data'] as List<dynamic>;

    return data
        .map((e) => ChatbotMessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChatbotMessageModel> sendMessage(
      SendChatbotMessageRequest request,
      ) async {
    final response = await dio.post(
      '/chatbot/messages',
      data: request.toJson(),
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final assistantMessage = data['assistant_message'] as Map<String, dynamic>;

    return ChatbotMessageModel.fromJson(assistantMessage);
  }

  Future<void> clearMessages() async {
    await dio.delete('/chatbot/messages');
  }
}
