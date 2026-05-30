import 'dart:io';
import 'dart:math';

import 'package:ai_money_assistant_app/features/dashboard/presentation/widgets/top_categories_section.dart';
import 'package:ai_money_assistant_app/l10n/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/fcm_service.dart';
import '../../../../core/utils/device_helper.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/budget_warnings_section.dart';
import '../widgets/category_pie_chart_section.dart';
import '../widgets/dashboard_summary_card.dart';
import '../widgets/dashboard_type_toggle.dart';
import '../widgets/quick_actions_section.dart';
import '../widgets/recent_transactions_section.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      ref.read(dashboardProvider.notifier).fetchDashboard();
      ref.read(notificationProvider.notifier).fetchAll();

      // final fcmToken = await FcmService.init();
      // if (fcmToken != null) {
      //   await ref.read(deviceTokenRepositoryProvider).saveToken(
      //     fcmToken: fcmToken,
      //     deviceName: Platform.isAndroid ? 'Android' : 'iOS',
      //     platform: Platform.isAndroid ? 'android' : 'ios',
      //   );
      // }

      final fcmToken = await FcmService.init(
        onTokenRefresh: (newToken) async {
          final deviceName = await DeviceHelper.getDeviceName();

          await ref.read(notificationProvider.notifier).saveFcmToken(
            fcmToken: newToken,
            deviceName: deviceName,
            platform: DeviceHelper.getPlatform(),
          );
        },
      );

      if (fcmToken != null) {
        final deviceName = await DeviceHelper.getDeviceName();

        await ref.read(notificationProvider.notifier).saveFcmToken(
          fcmToken: fcmToken,
          deviceName: deviceName,
          platform: DeviceHelper.getPlatform(),
        );
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        ref.read(notificationProvider.notifier).fetchAll();

        // Hiển thị một snackbar nhỏ thông báo nhanh
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message.notification?.title ?? "Có thông báo mới")),
        );
      });

    });
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);
    final l10n = AppLocalizations.of(context )!;

    return Scaffold(
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.dashboard == null
            ? Center(
          child: Text(
            // state.errorMessage ?? 'Không có dữ liệu dashboard',
            state.errorMessage?? l10n.noDashboardData,
          ),
        )
            : RefreshIndicator(
          onRefresh: () =>
              ref.read(dashboardProvider.notifier).fetchDashboard(),
          child: ListView(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 0),
            children: [
              _DashboardHeaderMenu(),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: state.selectedMonth,
                      decoration: InputDecoration(
                        labelText: l10n.month,
                      ),
                      items: List.generate(
                        12,
                            (index) => DropdownMenuItem(
                          value: index + 1,
                          // child: Text('Tháng ${index + 1}'),
                              child: Text(l10n.monthLabel(index + 1)),
                        ),
                      ),
                      onChanged: (value) async {
                        if (value == null) return;
                        await ref
                            .read(dashboardProvider.notifier)
                            .updateMonthYear(
                          year: state.selectedYear,
                          month: value,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: state.selectedYear,
                      decoration: InputDecoration(
                        labelText: l10n.year,
                      ),
                      items: List.generate(
                        6,
                            (index) {
                          final year = DateTime.now().year - 2 + index;
                          return DropdownMenuItem(
                            value: year,
                            child: Text('$year'),
                          );
                        },
                      ),
                      onChanged: (value) async {
                        if (value == null) return;
                        await ref
                            .read(dashboardProvider.notifier)
                            .updateMonthYear(
                          year: value,
                          month: state.selectedMonth,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DashboardSummaryCard(
                summary: state.dashboard!.summary,
              ),
              const SizedBox(height: 12),
              const QuickActionsSection(),
              const SizedBox(height: 12),
              DashboardTypeToggle(
                selectedType: state.selectedChartType,
                onChanged: (value) async {
                  await ref
                      .read(dashboardProvider.notifier)
                      .updateChartType(value);
                },
              ),
              const SizedBox(height: 12),
              CategoryPieChartSection(
                title: state.selectedChartType == 'expense'
                    ? l10n.expenseCategoryInMonth
                    : l10n.incomeCategoryInMonth,
                items: state.categoryBreakdown,
                month: state.selectedMonth,
                year: state.selectedYear,
              ),
              const SizedBox(height: 16),
              RecentTransactionsSection(
                items: state.dashboard!.recentTransactions,
              ),
              const SizedBox(height: 16),
              BudgetWarningsSection(
                items: state.dashboard!.budgetWarnings,
              ),
              const SizedBox(height: 16),
              TopCategoriesSection(
                items: state.dashboard!.topExpenseCategories,
              ),
              const SizedBox(height: 110,),
            ],
          ),
        ),
      ),
    );
  }
}


class _DashboardHeaderMenu extends ConsumerWidget {
  const _DashboardHeaderMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unreadCount = ref.watch(
      notificationProvider.select((state) => state.unreadCount),
    );

    return Row(
      children: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'profile') context.push('/profile');
            if (value == 'reports') context.push('/reports');
            if (value == 'budgets') context.push('/budgets');
            if (value == 'settings') context.push('/settings');
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'profile', child: Text('Hồ sơ')),
            PopupMenuItem(value: 'reports', child: Text('Báo cáo')),
            PopupMenuItem(value: 'budgets', child: Text('Ngân sách')),
            PopupMenuItem(value: 'settings', child: Text('Cài đặt')),
          ],
          child: Row(
            children: [
              const Icon(Icons.menu_rounded),
              const SizedBox(width: 8),
              // Text(
              //   // 'Menu',
              //   l10n.menu,
              //   style: Theme.of(context).textTheme.titleLarge?.copyWith(
              //     fontWeight: FontWeight.w800,
              //   ),
              // ),
              // const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => context.push('/notifications'),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}