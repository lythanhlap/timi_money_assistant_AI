import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/transaction_remote_datasource.dart';
import '../models/create_transaction_request.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_model.dart';
import '../models/update_transaction_category_request.dart';
import '../models/update_transaction_request.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final remote = ref.watch(transactionRemoteDataSourceProvider);
  return TransactionRepository(remote);
});

class TransactionRepository {
  TransactionRepository(this._remote);

  final TransactionRemoteDataSource _remote;

  Future<List<TransactionModel>> getAll(TransactionFilter filter) {
    return _remote.getAll(filter);
  }

  Future<TransactionModel> getById(int id) {
    return _remote.getById(id);
  }

  Future<TransactionModel> create(CreateTransactionRequest request) {
    return _remote.create(request);
  }

  Future<TransactionModel> update(int id, UpdateTransactionRequest request) {
    return _remote.update(id, request);
  }

  Future<void> delete(int id) {
    return _remote.delete(id);
  }

  Future<TransactionModel> updateCategory(
      int id,
      UpdateTransactionCategoryRequest request,
      ) {
    return _remote.updateCategory(id, request);
  }
}