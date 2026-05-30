import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';

class MoneyToolsScreen extends StatelessWidget {
  const MoneyToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              // 'MoneyTools',
              l10n.moneyTools, // Công cụ
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.pie_chart_outline),
                title: Text(l10n.budgets), // Ngân sách
                subtitle: Text(l10n.budgetsSubtitle), // Quản lý ngân sách và cảnh báo
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/budgets'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bar_chart_outlined),
                title: Text(l10n.reports), // Báo cáo
                subtitle: Text(l10n.reportsSubtitle), // Xem báo cáo tài chính
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/reports'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.category_outlined),
                title: Text(l10n.categories), // Danh mục
                subtitle: Text(l10n.categoriesSubtitle), // Quản lý danh mục thu/chi
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/categories'),
              ),
            ),
            const SizedBox(height: 12,),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l10n.notifications), // Thông báo
                subtitle: Text(l10n.notificationsSubtitle), // Quản lý thông báo
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notifications'),
              )
            ),
            const SizedBox(height: 12,),
            Card(
                child: ListTile(
                  leading: const Icon(Icons.savings, ),
                  title: Text(l10n.assistantTitle), // Thông báo
                  subtitle: Text(l10n.assistantIntro), // Quản lý thông báo
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/chatbot'),
                )
            )
          ],
        ),
      ),
    );
  }
}