import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/category_model.dart';
import '../../data/models/create_category_request.dart';
import '../../data/models/update_category_request.dart';
import '../../data/repositories/category_repository.dart';

final categoryProvider =
StateNotifierProvider<CategoryNotifier, CategoryState>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return CategoryNotifier(repository);
});

class CategoryState {
  final List<CategoryModel> categories;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;
  final String selectedFilter;

  const CategoryState({
    required this.categories,
    required this.isLoading,
    required this.isSaving,
    this.errorMessage,
    this.successMessage,
    required this.selectedFilter,
  });

  factory CategoryState.initial() {
    return const CategoryState(
      categories: [],
      isLoading: false,
      isSaving: false,
      errorMessage: null,
      successMessage: null,
      selectedFilter: 'all',
    );
  }

  CategoryState copyWith({
    List<CategoryModel>? categories,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    String? selectedFilter,
  }) {
    return CategoryState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      successMessage: successMessage,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class CategoryNotifier extends StateNotifier<CategoryState> {
  CategoryNotifier(this._repository) : super(CategoryState.initial());

  final CategoryRepository _repository;

  Future<void> fetchCategories() async {
    try {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
        successMessage: null,
      );

      final categories = await _repository.getAll();

      state = state.copyWith(
        isLoading: false,
        categories: categories,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được danh mục',
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Không tải được danh mục',
      );
    }
  }

  Future<bool> createCategory({
    required String name,
    required String type,
    String? icon,
    String? color,
  }) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final created = await _repository.create(
        CreateCategoryRequest(
          name: name.trim(),
          type: type,
          icon: icon?.trim().isEmpty == true ? null : icon?.trim(),
          color: color?.trim().isEmpty == true ? null : color?.trim(),
        ),
      );

      state = state.copyWith(
        isSaving: false,
        categories: [created, ...state.categories],
        successMessage: 'Tạo danh mục thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Tạo danh mục thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Tạo danh mục thất bại',
      );
      return false;
    }
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    required String type,
    String? icon,
    String? color,
  }) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final updated = await _repository.update(
        id,
        UpdateCategoryRequest(
          name: name.trim(),
          type: type,
          icon: icon?.trim().isEmpty == true ? null : icon?.trim(),
          color: color?.trim().isEmpty == true ? null : color?.trim(),
        ),
      );

      final newList = state.categories.map((item) {
        return item.id == id ? updated : item;
      }).toList();

      state = state.copyWith(
        isSaving: false,
        categories: newList,
        successMessage: 'Cập nhật danh mục thành công', // Cập nhật danh mục thành công
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Cập nhật danh mục thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Cập nhật danh mục thất bại',
      );
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      await _repository.delete(id);

      final newList = state.categories.where((item) => item.id != id).toList();

      state = state.copyWith(
        isSaving: false,
        categories: newList,
        successMessage: 'Xóa danh mục thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Xóa danh mục thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Xóa danh mục thất bại',
      );
      return false;
    }
  }

  void setFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
  }

  List<CategoryModel> get filteredCategories {
    if (state.selectedFilter == 'all') return state.categories;
    return state.categories
        .where((item) => item.type == state.selectedFilter)
        .toList();
  }

  void clearMessages() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
  }
}