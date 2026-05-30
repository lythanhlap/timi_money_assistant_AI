import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/voice_input_model.dart';
import 'voice_input_provider.dart';

class VoiceHistoryState {
  final bool isLoading;
  final List<VoiceInputModel> items;
  final VoiceInputModel? detail;
  final String? errorMessage;

  const VoiceHistoryState({
    this.isLoading = false,
    this.items = const [],
    this.detail,
    this.errorMessage,
  });

  VoiceHistoryState copyWith({
    bool? isLoading,
    List<VoiceInputModel>? items,
    VoiceInputModel? detail,
    String? errorMessage,
  }) {
    return VoiceHistoryState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      detail: detail ?? this.detail,
      errorMessage: errorMessage,
    );
  }
}

class VoiceHistoryNotifier extends StateNotifier<VoiceHistoryState> {
  final Ref ref;

  VoiceHistoryNotifier(this.ref) : super(const VoiceHistoryState());

  Future<void> fetchHistory() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final items = await ref.read(voiceRepositoryProvider).getHistory();
      state = state.copyWith(
        isLoading: false,
        items: items,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _errorText(error),
      );
    }
  }

  Future<void> fetchDetail(int id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final detail = await ref.read(voiceRepositoryProvider).getDetail(id);
      state = state.copyWith(
        isLoading: false,
        detail: detail,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _errorText(error),
      );
    }
  }

  String _errorText(Object error) {
    if (error is DioException && error.error != null) {
      return error.error.toString();
    }
    return error.toString();
  }
}

final voiceHistoryProvider =
    StateNotifierProvider<VoiceHistoryNotifier, VoiceHistoryState>((ref) {
  return VoiceHistoryNotifier(ref);
});
