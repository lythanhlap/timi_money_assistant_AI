import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../datasources/receipt_remote_datasource.dart';
import '../models/create_receipt_transaction_request.dart';
import '../models/create_split_transactions_request.dart';
import '../models/receipt_model.dart';

final receiptRepositoryProvider = Provider<ReceiptRepository>((ref) {
  final remote = ref.watch(receiptRemoteDataSourceProvider);
  return ReceiptRepository(remote);
});

class ReceiptRepository {
  ReceiptRepository(this._remote);

  final ReceiptRemoteDataSource _remote;

  Future<ReceiptModel> scanSingle(String imagePath) {
    return _remote.scanSingle(imagePath);
  }

  Future<ReceiptModel> scanSplit(String imagePath) {
    return _remote.scanSplit(imagePath);
  }

  Future<TransactionModel> createTransactionFromReceipt(
      CreateReceiptTransactionRequest request,
      ) {
    return _remote.createTransactionFromReceipt(request);
  }

  Future<List<TransactionModel>> createSplitTransactions(
      CreateSplitTransactionsRequest request,
      ) {
    return _remote.createSplitTransactions(request);
  }
}