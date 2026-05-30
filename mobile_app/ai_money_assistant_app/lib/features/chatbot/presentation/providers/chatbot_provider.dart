import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/chatbot_remote_datasource.dart';
import '../../data/models/chatbot_message_model.dart';
import '../../data/repositories/chatbot_repository.dart';

final chatbotRepositoryProvider = Provider<ChatbotRepository>((ref) {
  final dio = ref.read(dioProvider);

  return ChatbotRepository(
    ChatbotRemoteDataSource(dio),
  );
});

class ChatbotState {
  final bool isLoading;
  final bool isSending;
  final List<ChatbotMessageModel> messages;
  final String? errorMessage;

  const ChatbotState({
    this.isLoading = false,
    this.isSending = false,
    this.messages = const [],
    this.errorMessage,
  });

  ChatbotState copyWith({
    bool? isLoading,
    bool? isSending,
    List<ChatbotMessageModel>? messages,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatbotState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      messages: messages ?? this.messages,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ChatbotNotifier extends StateNotifier<ChatbotState> {
  ChatbotNotifier(this.repository) : super(const ChatbotState());

  final ChatbotRepository repository;

  Future<void> fetchMessages() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final messages = await repository.getMessages();
      state = state.copyWith(isLoading: false, messages: messages);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> sendMessage(String text) async {
    final content = text.trim();
    if (content.isEmpty) return;

    final tempUserMessage = ChatbotMessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: 0,
      role: 'user',
      content: content,
      createdAt: DateTime.now().toIso8601String(),
    );

    state = state.copyWith(
      isSending: true,
      clearError: true,
      messages: [...state.messages, tempUserMessage],
    );

    try {
      final assistantMessage = await repository.sendMessage(content);
      state = state.copyWith(
        isSending: false,
        messages: [...state.messages, assistantMessage],
      );
    } catch (e) {
      state = state.copyWith(isSending: false, errorMessage: e.toString());
    }
  }

  Future<void> clearMessages() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await repository.clearMessages();
      state = state.copyWith(isLoading: false, messages: const []);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final chatbotProvider =
StateNotifierProvider<ChatbotNotifier, ChatbotState>((ref) {
  return ChatbotNotifier(ref.read(chatbotRepositoryProvider));
});
