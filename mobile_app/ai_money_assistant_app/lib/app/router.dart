import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/profile/presentation/screens/change_password_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';

import '../features/categories/data/models/category_model.dart';
import '../features/categories/presentation/screens/categories_screen.dart';
import '../features/categories/presentation/screens/create_category_screen.dart';
import '../features/categories/presentation/screens/edit_category_screen.dart';

import '../features/reports/presentation/screens/reports_screen.dart';

import '../features/transactions/data/models/transaction_model.dart';
import '../features/transactions/presentation/screens/create_transaction_screen.dart';
import '../features/transactions/presentation/screens/edit_transaction_screen.dart';
import '../features/transactions/presentation/screens/transaction_detail_screen.dart';
import '../features/transactions/presentation/screens/transactions_screen.dart';

import '../features/dashboard/presentation/screens/dashboard_screen.dart';

import 'main_navigation_screen.dart';

import '../features/chatbot/presentation/screens/chatbot_screen.dart';

import '../features/receipts/presentation/screens/receipt_capture_screen.dart';
import '../features/voice/presentation/screens/voice_input_screen.dart';

import '../features/money_tools/presentation/screens/money_tools_screen.dart';

import '../features/budgets/data/models/budget_model.dart';
import '../features/budgets/presentation/screens/budget_detail_screen.dart';
import '../features/budgets/presentation/screens/budgets_screen.dart';
import '../features/budgets/presentation/screens/create_budget_screen.dart';
import '../features/budgets/presentation/screens/edit_budget_screen.dart';

import '../features/receipts/presentation/screens/receipt_scan_screen.dart';

import '../features/assistant/presentation/screens/ai_transaction_assistant_screen.dart';

import '../features/voice/data/models/voice_input_model.dart';
import '../features/voice/presentation/screens/voice_confirm_screen.dart';
import '../features/voice/presentation/screens/voice_detail_screen.dart';
import '../features/voice/presentation/screens/voice_history_screen.dart';

import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/notifications/presentation/screens/notification_detail_screen.dart';

import '../features/settings/presentation/pages/terms_screen.dart';
import '../features/settings/presentation/pages/privacy_screen.dart';


final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ValueNotifier<int>(0);

  ref.listen<AuthState>(authProvider, (_, __) {
    notifier.value++;
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/categories/create',
        builder: (context, state) => const CreateCategoryScreen(),
      ),
      GoRoute(
        path: '/categories/edit',
        builder: (context, state) {
          final category = state.extra as CategoryModel;
          return EditCategoryScreen(category: category);
        },
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/transactions/create',
        builder: (context, state) => const CreateTransactionScreen(),
      ),
      GoRoute(
        path: '/transactions/edit',
        builder: (context, state) {
          final transaction = state.extra as TransactionModel;
          return EditTransactionScreen(transaction: transaction);
        },
      ),
      GoRoute(
        path: '/transactions/edit',
        builder: (context, state) {
          final transaction = state.extra as TransactionModel;

          return EditTransactionScreen(
            transaction: transaction,
          );
        },
      ),
      GoRoute(
        path: '/transactions/detail',
        builder: (context, state) {
          final transaction = state.extra as TransactionModel;
          return TransactionDetailScreen(transaction: transaction);
        },
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/chatbot',
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        path: '/receipts/capture',
        builder: (context, state) => const ReceiptCaptureScreen(),
      ),
      GoRoute(
        path: '/voice/input',
        builder: (context, state) => const VoiceInputScreen(),
      ),
      GoRoute(
        path: '/money-tools',
        builder: (context, state) => const MoneyToolsScreen(),
      ),
      GoRoute(
        path: '/budgets',
        builder: (context, state) => const BudgetsScreen(),
      ),
      GoRoute(
        path: '/budgets/create',
        builder: (context, state) => const CreateBudgetScreen(),
      ),
      GoRoute(
        path: '/budgets/edit',
        builder: (context, state) {
          final budget = state.extra as BudgetModel;
          return EditBudgetScreen(budget: budget);
        },
      ),
      // GoRoute(
      //   path: '/budgets/detail',
      //   builder: (context, state) {
      //     final budget = state.extra as BudgetModel;
      //     return BudgetDetailScreen(budget: budget);
      //   },
      // ),
      GoRoute(
        path: '/budgets/detail',
        builder: (context, state) {
          final extra = state.extra;

          if (extra is BudgetModel) {
            return BudgetDetailScreen(budget: extra);
          } else if (extra is int) {
            return BudgetDetailScreen(budgetId: extra);
          }

          throw Exception('Invalid budget detail data');
        },
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/receipts/scan',
        builder: (context, state) => const ReceiptScanScreen(),
      ),
      GoRoute(
        path: '/assistant',
        builder: (context, state) => const AiTransactionAssistantScreen(),
      ),
      GoRoute(
        path: '/voice/confirm',
        builder: (context, state) {
          final voiceInput = state.extra as VoiceInputModel;
          return VoiceConfirmScreen(voiceInput: voiceInput);
        },
      ),
      GoRoute(
        path: '/voice/history',
        builder: (context, state) => const VoiceHistoryScreen(),
      ),
      GoRoute(
        path: '/voice/detail',
        builder: (context, state) {
          final id = state.extra as int;
          return VoiceDetailScreen(voiceInputId: id);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/notifications/detail',
        builder: (context, state) {
          final id = state.extra as int;
          return NotificationDetailScreen(notificationId: id);
        },
      ),
      GoRoute(
        path: '/chatbot',
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (context, state) {
          return const TermsScreen();
        },
      ),

      GoRoute(
        path: '/privacy',
        builder: (context, state) {
          return const PrivacyScreen();
        },
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;

      print(
        'ROUTER: location=$location isLoading=${authState.isLoading} isAuthenticated=${authState.isAuthenticated}',
      );

      // if (authState.isLoading) {
      //   return location == '/splash' ? null : '/splash';
      // }
      if (authState.isRestoringSession) {
        return location == '/splash' ? null : '/splash';
      }

      if (!authState.isAuthenticated) {
        // if (location == '/login' || location == '/register') return null;

        final isPublicRoute =
            location == '/login' ||
                location == '/register' ||
                location == '/terms' ||
                location == '/privacy';

        if (isPublicRoute) return null;

        return '/login';
      }

      if (location == '/login' ||
          location == '/register' ||
          location == '/splash') {
        return '/home';
      }

      return null;
    },
  );
});