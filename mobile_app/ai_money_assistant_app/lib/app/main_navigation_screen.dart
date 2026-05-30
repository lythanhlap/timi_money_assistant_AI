import 'dart:math';

import 'package:flutter/material.dart';

import '../features/assistant/presentation/screens/ai_transaction_assistant_screen.dart';
import '../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../features/money_tools/presentation/screens/money_tools_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/transactions/presentation/screens/transactions_screen.dart';
import '../l10n/app_localizations.dart';
import '../shared/dialogs/create_transaction_action_sheet.dart';
import '../shared/widgets/global_fab_overlay.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    const DashboardScreen(),      // index 0
    const TransactionsScreen(fromBottomNav: true,),   // index 1
    const SizedBox.shrink(),   // index 2 = Create placeholder SizedBox.shrink(),
    const MoneyToolsScreen(),     // index 3
    const SettingsScreen(),       // index 4
  ];

  Future<void> _onDestinationSelected(int index) async {
    // if (index == 2) {
    //   await CreateTransactionActionSheet.show(context);
    //   return;
    // }
    if (index == 2) {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const AiTransactionAssistantScreen(),
        ),
      );
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
     // final visibleIndex = _currentIndex == 2 ? 0 : _currentIndex;

    final l10n = AppLocalizations.of(context)!;
    final visibleIndex = _currentIndex;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: visibleIndex,
            children: _screens,
          ),
          const GlobalFabOverlay(
            chatUnreadCount: 1,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 60,
        selectedIndex: visibleIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: l10n.naviHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: l10n.naviTransactions,
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: l10n.naviCreate,
          ),
          NavigationDestination(
            icon: Icon(Icons.widgets_outlined),
            selectedIcon: Icon(Icons.widgets),
            label: l10n.naviMoneyTools,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: l10n.naviSettings,
          ),
        ],
      ),
    );
  }
}
