import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/report_by_category_item_model.dart';
import '../models/report_cash_flow_item_model.dart';
import '../models/report_daily_item_model.dart';
import '../models/report_monthly_item_model.dart';
import '../models/report_overview_model.dart';
import '../models/report_weekly_item_model.dart';

final reportRemoteDataSourceProvider =
Provider<ReportRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return ReportRemoteDataSource(dio);
});

class ReportRemoteDataSource {
  ReportRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ReportOverviewModel> getOverview({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportOverview,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
      },
    );

    final apiResponse = ApiResponse<ReportOverviewModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => ReportOverviewModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<List<ReportDailyItemModel>> getDaily({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportDaily,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
      },
    );

    final apiResponse = ApiResponse<List<ReportDailyItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final items = (value['items'] as List<dynamic>);
        return items
            .map((e) => ReportDailyItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<List<ReportWeeklyItemModel>> getWeekly({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportWeekly,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
      },
    );

    final apiResponse = ApiResponse<List<ReportWeeklyItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final items = (value['items'] as List<dynamic>);
        return items
            .map((e) => ReportWeeklyItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<List<ReportMonthlyItemModel>> getMonthly({
    required int year,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportMonthly,
      queryParameters: {
        'year': year,
      },
    );

    final apiResponse = ApiResponse<List<ReportMonthlyItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final items = (value['items'] as List<dynamic>);
        return items
            .map((e) => ReportMonthlyItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<List<ReportByCategoryItemModel>> getByCategory({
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

    final apiResponse = ApiResponse<List<ReportByCategoryItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final items = (value['items'] as List<dynamic>);
        return items
            .map((e) =>
            ReportByCategoryItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<List<ReportCashFlowItemModel>> getCashFlow({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await _dio.get(
      ApiConstants.reportCashFlow,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
      },
    );

    final apiResponse = ApiResponse<List<ReportCashFlowItemModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final items = (value['items'] as List<dynamic>);
        return items
            .map((e) =>
            ReportCashFlowItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }
}