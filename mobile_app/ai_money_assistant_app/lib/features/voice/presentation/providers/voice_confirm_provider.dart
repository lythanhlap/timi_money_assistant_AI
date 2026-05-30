import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../../data/models/create_voice_transaction_request.dart';
import 'voice_input_provider.dart';

class VoiceConfirmState {
  final bool isSaving;
  final bool isSaved;
  final TransactionModel? transaction;
  final String? errorMessage;

  const VoiceConfirmState({
    this.isSaving = false,
    this.isSaved = false,
    this.transaction,
    this.errorMessage,
  });

  VoiceConfirmState copyWith({
    bool? isSaving,
    bool? isSaved,
    TransactionModel? transaction,
    String? errorMessage,
  }) {
    return VoiceConfirmState(
      isSaving: isSaving ?? this.isSaving,
      isSaved: isSaved ?? this.isSaved,
      transaction: transaction ?? this.transaction,
      errorMessage: errorMessage,
    );
  }
}

class VoiceConfirmNotifier extends StateNotifier<VoiceConfirmState> {
  final Ref ref;

  VoiceConfirmNotifier(this.ref) : super(const VoiceConfirmState());

  Future<TransactionModel?> save(CreateVoiceTransactionRequest request) async {
    state = state.copyWith(isSaving: true, errorMessage: null);

    try {
      final transaction = await ref
          .read(voiceRepositoryProvider)
          .createTransactionFromVoice(request);

      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        transaction: transaction,
        errorMessage: null,
      );
      return transaction;
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: _errorText(error),
      );
      return null;
    }
  }

  void reset() {
    state = const VoiceConfirmState();
  }

  String _errorText(Object error) {
    if (error is DioException && error.error != null) {
      return error.error.toString();
    }
    return error.toString();
  }
}

final voiceConfirmProvider =
    StateNotifierProvider<VoiceConfirmNotifier, VoiceConfirmState>((ref) {
  return VoiceConfirmNotifier(ref);
});
