import '../datasources/chatbot_remote_datasource.dart';
import '../models/chatbot_message_model.dart';
import '../models/send_chatbot_message_request.dart';

class ChatbotRepository {
  final ChatbotRemoteDataSource remoteDataSource;

  const ChatbotRepository(this.remoteDataSource);

  Future<List<ChatbotMessageModel>> getMessages({int limit = 50}) {
    return remoteDataSource.getMessages(limit: limit);
  }

  Future<ChatbotMessageModel> sendMessage(String message) {
    return remoteDataSource.sendMessage(
      SendChatbotMessageRequest(message: message),
    );
  }

  Future<void> clearMessages() {
    return remoteDataSource.clearMessages();
  }
}
