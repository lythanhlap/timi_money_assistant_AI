import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/budget_progress_model.dart';
import '../../data/models/create_budget_request.dart';
import '../../data/models/update_budget_request.dart';
import '../../data/repositories/budget_repository.dart';

final budgetFormProvider =
StateNotifierProvider<BudgetFormNotifier, BudgetFormState>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetFormNotifier(repository);
});

// fix load A 1-2s util to B
// class BudgetFormState {
//   final bool isSaving;
//   final BudgetModel? budget;
//   final BudgetProgressModel? progress;
//   final String? errorMessage;
//   final String? successMessage;
//
//   const BudgetFormState({
//     required this.isSaving,
//     this.budget,
//     this.progress,
//     this.errorMessage,
//     this.successMessage,
//   });
//
//   factory BudgetFormState.initial() {
//     return const BudgetFormState(
//       isSaving: false,
//       budget: null,
//       progress: null,
//       errorMessage: null,
//       successMessage: null,
//     );
//   }
//
//   BudgetFormState copyWith({
//     bool? isSaving,
//     BudgetModel? budget,
//     BudgetProgressModel? progress,
//     String? errorMessage,
//     String? successMessage,
//   }) {
//     return BudgetFormState(
//       isSaving: isSaving ?? this.isSaving,
//       budget: budget ?? this.budget,
//       progress: progress ?? this.progress,
//       errorMessage: errorMessage,
//       successMessage: successMessage,
//     );
//   }
// }

class BudgetFormState {
  final bool isSaving;
  final bool isDetailLoading;
  final BudgetModel? budget;
  final BudgetProgressModel? progress;
  final String? errorMessage;
  final String? successMessage;

  const BudgetFormState({
    required this.isSaving,
    required this.isDetailLoading,
    this.budget,
    this.progress,
    this.errorMessage,
    this.successMessage,
  });

  factory BudgetFormState.initial() {
    return const BudgetFormState(
      isSaving: false,
      isDetailLoading: false,
      budget: null,
      progress: null,
      errorMessage: null,
      successMessage: null,
    );
  }

  BudgetFormState copyWith({
    bool? isSaving,
    bool? isDetailLoading,
    BudgetModel? budget,
    BudgetProgressModel? progress,
    String? errorMessage,
    String? successMessage,
    bool clearBudget = false,
    bool clearProgress = false,
  }) {
    return BudgetFormState(
      isSaving: isSaving ?? this.isSaving,
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      budget: clearBudget ? null : (budget ?? this.budget),
      progress: clearProgress ? null : (progress ?? this.progress),
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class BudgetFormNotifier extends StateNotifier<BudgetFormState> {
  BudgetFormNotifier(this._repository) : super(BudgetFormState.initial());

  final BudgetRepository _repository;

  Future<BudgetModel?> create(CreateBudgetRequest request) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final created = await _repository.create(request);

      state = state.copyWith(
        isSaving: false,
        budget: created,
        successMessage: 'Tạo ngân sách thành công',
      );

      return created;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Tạo ngân sách thất bại',
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Tạo ngân sách thất bại',
      );
      return null;
    }
  }

  Future<BudgetModel?> update(int id, UpdateBudgetRequest request) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      final updated = await _repository.update(id, request);

      state = state.copyWith(
        isSaving: false,
        budget: updated,
        successMessage: 'Cập nhật ngân sách thành công',
      );

      return updated;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Cập nhật ngân sách thất bại',
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Cập nhật ngân sách thất bại',
      );
      return null;
    }
  }

  Future<bool> delete(int id) async {
    try {
      state = state.copyWith(
        isSaving: true,
        errorMessage: null,
        successMessage: null,
      );

      await _repository.delete(id);

      state = state.copyWith(
        isSaving: false,
        successMessage: 'Xóa ngân sách thành công',
      );

      return true;
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isSaving: false,
        errorMessage:
        err is ApiException ? err.message : 'Xóa ngân sách thất bại',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Xóa ngân sách thất bại',
      );
      return false;
    }
  }

  // // fix load A 1-2s util to B
  // Future<void> fetchDetail(int id) async {
  //   try {
  //     final budget = await _repository.getById(id);
  //     final progress = await _repository.getProgress(id);
  //
  //     state = state.copyWith(
  //       budget: budget,
  //       progress: progress,
  //     );
  //   } catch (_) {}
  // }
  Future<void> fetchDetail(int id) async {
    try {
      state = state.copyWith(
        isDetailLoading: true,
        clearBudget: true,
        clearProgress: true,
        errorMessage: null,
      );

      final budget = await _repository.getById(id);
      final progress = await _repository.getProgress(id);

      state = state.copyWith(
        isDetailLoading: false,
        budget: budget,
        progress: progress,
      );
    } on DioException catch (e) {
      final err = e.error;
      state = state.copyWith(
        isDetailLoading: false,
        errorMessage:
        err is ApiException ? err.message : 'Không tải được chi tiết ngân sách',
        clearBudget: true,
        clearProgress: true,
      );
    } catch (_) {
      state = state.copyWith(
        isDetailLoading: false,
        errorMessage: 'Không tải được chi tiết ngân sách',
        clearBudget: true,
        clearProgress: true,
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
  }

  // fix load A 1-2s util to B
  void resetDetail() {
    state = state.copyWith(
      isDetailLoading: false,
      clearBudget: true,
      clearProgress: true,
      errorMessage: null,
      successMessage: null,
    );
  }
}