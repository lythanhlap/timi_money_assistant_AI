import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dashboard_category_breakdown_item_model.dart';
import '../models/dashboard_model.dart';

final dashboardRemoteDataSourceProvider =
Provider<DashboardRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return DashboardRemoteDataSource(dio);
});

class DashboardRemoteDataSource {
  DashboardRemoteDataSource(this._dio);

  final Dio _dio;

  Future<DashboardModel> getDashboard({
    required int year,
    required int month,
  }) async {
    final response = await _dio.get(
      ApiConstants.dashboard,
      queryParameters: {
        'year': year,
        'month': month,
      },
    );

    final apiResponse = ApiResponse<DashboardModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => DashboardModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<List<DashboardCategoryBreakdownItemModel>> getCategoryBreakdown({
    required String fromDate,
    required String toDate,
    required String type,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportByCategory,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
        'type': type,
      },
    );

    final apiResponse =
    ApiResponse<List<DashboardCategoryBreakdownItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final list = value['items'] as List<dynamic>;
        return list
            .map(
              (e) => DashboardCategoryBreakdownItemModel.fromJson(
            e as Map<String, dynamic>,
          ),
        )
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }
}