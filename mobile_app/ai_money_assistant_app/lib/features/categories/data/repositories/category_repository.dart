import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datasources/category_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/create_category_request.dart';
import '../models/update_category_request.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final remote = ref.watch(categoryRemoteDataSourceProvider);
  return CategoryRepository(remote);
});

class CategoryRepository {
  CategoryRepository(this._remote);

  final CategoryRemoteDataSource _remote;

  Future<List<CategoryModel>> getAll() {
    return _remote.getAll();
  }

  Future<CategoryModel> getById(int id) {
    return _remote.getById(id);
  }

  Future<CategoryModel> create(CreateCategoryRequest request) {
    return _remote.create(request);
  }

  Future<CategoryModel> update(int id, UpdateCategoryRequest request) {
    return _remote.update(id, request);
  }

  Future<void> delete(int id) {
    return _remote.delete(id);
  }
}

//middleware of datasource with provider