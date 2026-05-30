import '../../../transactions/data/models/transaction_model.dart';
import 'dashboard_budget_warning_model.dart';
import 'dashboard_summary_model.dart';
import 'top_expense_category_model.dart';

class DashboardModel {
  final int month;
  final int year;
  final DashboardSummaryModel summary;
  final List<TransactionModel> recentTransactions;
  final List<DashboardBudgetWarningModel> budgetWarnings;
  final List<TopExpenseCategoryModel> topExpenseCategories;
  final List<dynamic> aiSuggestions;

  DashboardModel({
    required this.month,
    required this.year,
    required this.summary,
    required this.recentTransactions,
    required this.budgetWarnings,
    required this.topExpenseCategories,
    required this.aiSuggestions,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      month: json['month'] as int,
      year: json['year'] as int,
      summary: DashboardSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      recentTransactions: (json['recent_transactions'] as List<dynamic>? ?? [])
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      budgetWarnings: (json['budget_warnings'] as List<dynamic>? ?? [])
          .map((e) =>
          DashboardBudgetWarningModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topExpenseCategories:
      (json['top_expense_categories'] as List<dynamic>? ?? [])
          .map((e) =>
          TopExpenseCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      aiSuggestions: json['ai_suggestions'] as List<dynamic>? ?? [],
    );
  }
}