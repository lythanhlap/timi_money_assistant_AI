import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/create_category_request.dart';
import '../models/update_category_request.dart';

final categoryRemoteDataSourceProvider =
Provider<CategoryRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return CategoryRemoteDataSource(dio);
});

class CategoryRemoteDataSource {
  CategoryRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<CategoryModel>> getAll() async {
    final response = await _dio.get(ApiConstants.categories);

    final apiResponse = ApiResponse<List<CategoryModel>>.fromJson(
      response.data as Map<String, dynamic>,
          (value) {
        final list = value as List<dynamic>;
        return list
            .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );

    return apiResponse.data ?? [];
  }

  Future<CategoryModel> getById(int id) async {
    final response = await _dio.get('${ApiConstants.categories}/$id');

    final apiResponse = ApiResponse<CategoryModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => CategoryModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<CategoryModel> create(CreateCategoryRequest request) async {
    final response = await _dio.post(
      ApiConstants.categories,
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<CategoryModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => CategoryModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<CategoryModel> update(
      int id,
      UpdateCategoryRequest request,
      ) async {
    final response = await _dio.put(
      '${ApiConstants.categories}/$id',
      data: request.toJson(),
    );

    final apiResponse = ApiResponse<CategoryModel>.fromJson(
      response.data as Map<String, dynamic>,
          (value) => CategoryModel.fromJson(value as Map<String, dynamic>),
    );

    return apiResponse.data!;
  }

  Future<void> delete(int id) async {
    final response = await _dio.delete('${ApiConstants.categories}/$id');

    ApiResponse<void>.fromJson(
      response.data as Map<String, dynamic>,
      null,
    );
  }
}