import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/create_receipt_transaction_request.dart';
import '../models/create_split_transactions_request.dart';
import '../models/receipt_model.dart';
import '../../../transactions/data/models/transaction_model.dart';

final receiptRemoteDataSourceProvider =
Provider<ReceiptRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return ReceiptRemoteDataSource(dio);
});

class ReceiptRemoteDataSource {
  ReceiptRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ReceiptModel> scanSingle(String imagePath) async {
    final formData = FormData.fromMap({
      'receipt': await MultipartFile.fromFile(imagePath),
    });

    final response = await _dio.post(
      ApiConstants.receiptScan,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 90),
      ),
    );

    final apiResponse = ApiResponse<ReceiptModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => ReceiptModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<ReceiptModel> scanSplit(String imagePath) async {
    final formData = FormData.fromMap({
      'receipt': await MultipartFile.fromFile(imagePath),
    });

    final response = await _dio.post(
      ApiConstants.receiptScanSplit,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 90),
      ),
    );

    final apiResponse = ApiResponse<ReceiptModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => ReceiptModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<TransactionModel> createTransactionFromReceipt(
      CreateReceiptTransactionRequest request,
      ) async {
    final response = await _dio.post(
      ApiConstants.receiptCreateTransaction,
      data: request.toJson(),
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final transactionJson = data['transaction'] as Map<String, dynamic>;

    return TransactionModel.fromJson(transactionJson);
  }

  Future<List<TransactionModel>> createSplitTransactions(
      CreateSplitTransactionsRequest request,
      ) async {
    final response = await _dio.post(
      ApiConstants.receiptSplitTransactions,
      data: request.toJson(),
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final list = (data['transactions'] ?? []) as List<dynamic>;

    return list
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}