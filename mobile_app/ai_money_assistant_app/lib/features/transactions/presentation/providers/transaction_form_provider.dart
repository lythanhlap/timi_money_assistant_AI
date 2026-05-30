import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/create_transaction_request.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/update_transaction_request.dart';
import '../../data/repositories/transaction_repository.dart';

final transactionFormProvider =
StateNotifierProvider<TransactionFormNotifier, TransactionFormState>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionFormNotifier(repository);
});

class TransactionFormState {
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;

  const TransactionFormState({
    required this.isSaving,
    this.errorMessage,
    this.successMessage,
  });

  factory TransactionFormState.initial() {
    return const TransactionFormState(
      isSaving: false,
      errorMessage: null,
      successMessage: null,
    );
  }

  TransactionFormState copyWith({
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
  }) {
    return TransactionFormState(
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class TransactionFormNotifier extends StateNotifier<TransactionFormState> {
  TransactionFormNotifier(this._repository)
      : super(TransactionFormState.initial());

  final TransactionRepository _repository;

  Future<TransactionModel?> create(CreateTransactionRequest request) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final created = await _repository.create(request);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Tạo giao dịch thành công',
      );

      return created;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Tạo giao dịch thất bại',
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Tạo giao dịch thất bại',
      );
      return null;
    }
  }

  Future<TransactionModel?> update(
      int id,
      UpdateTransactionRequest request,
      ) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final updated = await _repository.update(id, request);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Cập nhật giao dịch thành công',
      );

      return updated;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Cập nhật giao dịch thất bại',
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Cập nhật giao dịch thất bại',
      );
      return null;
    }
  }

  Future<bool> delete(int id) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      await _repository.delete(id);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Xóa giao dịch thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Xóa giao dịch thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Xóa giao dịch thất bại',
      );
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
  }
}