import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/budget_model.dart';
import '../models/budget_progress_model.dart';
import '../models/create_budget_request.dart';
import '../models/update_budget_request.dart';
import '../models/budget_overview_model.dart';

final budgetRemoteDataSourceProvider =
Provider<BudgetRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return BudgetRemoteDataSource(dio);
});

class BudgetRemoteDataSource {
  BudgetRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<BudgetModel>> getAll() async {
    final response = await _dio.get(ApiConstants.budgets);

    final apiResponse = ApiResponse<List<BudgetModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final list = value as List<dynamic>;
        return list
            .map((e) => BudgetModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<BudgetModel> getById(int id) async {
    final response = await _dio.get('${ApiConstants.budgets}/$id');

    final apiResponse = ApiResponse<BudgetModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => BudgetModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<BudgetModel> create(CreateBudgetRequest request) async {
    final response = await _dio.post(
      ApiConstants.budgets,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<BudgetModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => BudgetModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<BudgetModel> update(int id, UpdateBudgetRequest request) async {
    final response = await _dio.put(
      '${ApiConstants.budgets}/$id',
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<BudgetModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => BudgetModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<void> delete(int id) async {
    final response = await _dio.delete('${ApiConstants.budgets}/$id');

    ApiResponse<void>.fromJson(
      response.data as Map<String, dynamic>,
      null,
    );
  }

  Future<BudgetProgressModel> getProgress(int id) async {
    final response = await _dio.get('${ApiConstants.budgets}/$id/progress');

    final apiResponse = ApiResponse<BudgetProgressModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => BudgetProgressModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<List<BudgetProgressModel>> getWarnings() async {
    final response = await _dio.get('${ApiConstants.budgets}/warnings');

    final apiResponse = ApiResponse<List<BudgetProgressModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final list = value as List<dynamic>;
        return list
            .map((e) => BudgetProgressModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<BudgetOverviewModel> getOverview({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _dio.get(
      '${ApiConstants.budgets}/overview',
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
      },
    );

    final apiResponse = ApiResponse<BudgetOverviewModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => BudgetOverviewModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }
}