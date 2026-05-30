import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/voice_remote_datasource.dart';
import '../../data/models/voice_input_model.dart';
import '../../data/repositories/voice_repository.dart';

final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  final dio = ref.read(dioProvider);
  return VoiceRepository(
    VoiceRemoteDataSource(dio),
  );
});

class VoiceInputState {
  final bool isLoading;
  final bool isParsing;
  final String transcript;
  final VoiceInputModel? voiceInput;
  final String? errorMessage;

  const VoiceInputState({
    this.isLoading = false,
    this.isParsing = false,
    this.transcript = '',
    this.voiceInput,
    this.errorMessage,
  });

  VoiceInputState copyWith({
    bool? isLoading,
    bool? isParsing,
    String? transcript,
    VoiceInputModel? voiceInput,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VoiceInputState(
      isLoading: isLoading ?? this.isLoading,
      isParsing: isParsing ?? this.isParsing,
      transcript: transcript ?? this.transcript,
      voiceInput: voiceInput ?? this.voiceInput,
      errorMessage: clearError ? null : errorMessage,
    );
  }
}

class VoiceInputNotifier extends StateNotifier<VoiceInputState> {
  VoiceInputNotifier(this.repository) : super(const VoiceInputState());

  final VoiceRepository repository;

  void setTranscript(String value) {
    state = state.copyWith(
      transcript: value,
      clearError: true,
    );
  }

  Future<void> parse() async {
    final text = state.transcript.trim();

    if (text.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Vui lòng nhập nội dung giọng nói',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      isParsing: true,
      clearError: true,
    );

    try {
      final result = await repository.parseVoice(text);

      state = state.copyWith(
        isLoading: false,
        isParsing: false,
        voiceInput: result,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isParsing: false,
        errorMessage: e.toString(),
      );
    }
  }

  void clear() {
    state = const VoiceInputState();
  }
}

final voiceInputProvider =
StateNotifierProvider<VoiceInputNotifier, VoiceInputState>((ref) {
  return VoiceInputNotifier(
    ref.read(voiceRepositoryProvider),
  );
});