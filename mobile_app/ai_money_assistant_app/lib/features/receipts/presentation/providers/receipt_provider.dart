import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/create_receipt_transaction_request.dart';
import '../../data/models/create_split_transactions_request.dart';
import '../../data/models/receipt_model.dart';
import '../../data/repositories/receipt_repository.dart';
import '../../../transactions/data/models/transaction_model.dart';

final receiptProvider =
StateNotifierProvider<ReceiptNotifier, ReceiptState>((ref) {
  final repository = ref.watch(receiptRepositoryProvider);
  return ReceiptNotifier(repository);
});

class ReceiptState {
  final bool isScanning;
  final bool isSaving;
  final ReceiptModel? scannedReceipt;
  final String? errorMessage;
  final String? successMessage;
  // final List<dynamic> createdTransactions;
  final List<TransactionModel> createdTransactions;
  final TransactionModel? createdTransaction;

  const ReceiptState({
    required this.isScanning,
    required this.isSaving,
    this.scannedReceipt,
    this.errorMessage,
    this.successMessage,
    required this.createdTransactions,//them
    this.createdTransaction,
  });

  factory ReceiptState.initial() {
    return const ReceiptState(
      isScanning: false,
      isSaving: false,
      createdTransactions: [],
    );
  }

  ReceiptState copyWith({
    bool? isScanning,
    bool? isSaving,
    ReceiptModel? scannedReceipt,
    String? errorMessage,
    String? successMessage,
    bool clearReceipt = false,
    // List<dynamic>? createdTransactions,
    List<TransactionModel>? createdTransactions,
    TransactionModel? createdTransaction,
    bool clearCreatedTransaction = false,
  }) {
    return ReceiptState(
      isScanning: isScanning ?? this.isScanning,
      isSaving: isSaving ?? this.isSaving,
      scannedReceipt:
      clearReceipt ? null : (scannedReceipt ?? this.scannedReceipt),
      errorMessage: errorMessage,
      successMessage: successMessage,
      createdTransactions: createdTransactions ?? this.createdTransactions,
      createdTransaction: clearCreatedTransaction
          ? null
          : (createdTransaction ?? this.createdTransaction),
    );
  }
}

class ReceiptNotifier extends StateNotifier<ReceiptState> {
  ReceiptNotifier(this._repository) : super(ReceiptState.initial());

  final ReceiptRepository _repository;

  Future<void> scanSingle(String imagePath) async {
    try {
      state = state.copyWith(
        isScanning: true,
        clearReceipt: true,
        errorMessage: null,
        successMessage: null,

      );

      final receipt = await _repository.scanSingle(imagePath);

      state = state.copyWith(
        isScanning: false,
        scannedReceipt: receipt,
        successMessage: 'Quét hóa đơn thành công',
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isScanning: false,
        errorMessage:
        err is ApiException ? err.message : 'Quét hóa đơn thất bại',
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: 'Quét hóa đơn thất bại: $e',
      );
    }
  }

  Future<void> scanSplit(String imagePath) async {
    try {
      state = state.copyWith(
        isScanning: true,
        clearReceipt: true,
        errorMessage: null,
        successMessage: null,
      );

      final receipt = await _repository.scanSplit(imagePath);

      state = state.copyWith(
        isScanning: false,
        scannedReceipt: receipt,
        successMessage: 'Quét và phân tách hóa đơn thành công',
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isScanning: false,
        errorMessage:
        err is ApiException ? err.message : 'Quét hóa đơn thất bại',
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: 'Quét hóa đơn thất bại: $e',
      );
    }
  }

  Future<bool> createTransactionFromReceipt(
      CreateReceiptTransactionRequest request,
      ) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
        clearCreatedTransaction: true,
        createdTransactions: [],
      );

      final transaction =
      await _repository.createTransactionFromReceipt(request);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Đã tạo giao dịch từ hóa đơn',
        createdTransaction: transaction,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Tạo giao dịch thất bại: $e',
      );
      return false;
    }
  }

  Future<bool> createSplitTransactions(
      CreateSplitTransactionsRequest request,
      ) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
        createdTransactions: [],
      );

      final transactions = await _repository.createSplitTransactions(request);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Đã tạo giao dịch từ hóa đơn',
        createdTransactions: transactions,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Tạo giao dịch thất bại: $e',
      );
      return false;
    }
  }

  void clear() {
    state = ReceiptState.initial();
  }
}