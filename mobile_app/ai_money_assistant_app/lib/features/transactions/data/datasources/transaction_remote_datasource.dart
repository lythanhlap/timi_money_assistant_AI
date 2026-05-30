import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/create_transaction_request.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_model.dart';
import '../models/update_transaction_category_request.dart';
import '../models/update_transaction_request.dart';

final transactionRemoteDataSourceProvider =
Provider<TransactionRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return TransactionRemoteDataSource(dio);
});

class TransactionRemoteDataSource {
  TransactionRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<TransactionModel>> getAll(TransactionFilter filter) async {
    final response = await _dio.get(
      ApiConstants.transactions,
      queryParameters: filter.toQuery(),
    );

    final apiResponse = ApiResponse<List<TransactionModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final list = value as List<dynamic>;
        return list
            .map(
              (item) =>
              TransactionModel.fromJson(item as Map<String, dynamic>),
        )
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<TransactionModel> getById(int id) async {
    final response = await _dio.get('${ApiConstants.transactions}/$id');

    final apiResponse = ApiResponse<TransactionModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => TransactionModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<TransactionModel> create(CreateTransactionRequest request) async {
    final response = await _dio.post(
      ApiConstants.transactions,
      data: request.toJson(),
    );
    // print('Res: ${response}');
    // print('Res status: ${response.statusCode}');
    final apiResponse = ApiResponse<TransactionModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => TransactionModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<TransactionModel> update(
      int id,
      UpdateTransactionRequest request,
      ) async {
    final response = await _dio.put(
      '${ApiConstants.transactions}/$id',
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<TransactionModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => TransactionModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<void> delete(int id) async {
    final response = await _dio.delete('${ApiConstants.transactions}/$id');

    ApiResponse<void>.fromJson(
      response.data as Map<String, dynamic>,
      null,
    );
  }

  Future<TransactionModel> updateCategory(
      int id,
      UpdateTransactionCategoryRequest request,
      ) async {
    final response = await _dio.put(
      '${ApiConstants.transactions}/$id/category',
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<TransactionModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => TransactionModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }
}