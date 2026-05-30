import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_item.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(notificationProvider.notifier).fetchAll();
    });
  }

  Future<void> _refresh() {
    return ref.read(notificationProvider.notifier).fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        // title: Text('Thông báo (${state.unreadCount})'),
        title: Text(l10n.notificationsTitle(state.unreadCount)),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Builder(
          builder: (context) {
            if (state.isLoading && state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage != null && state.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 80),
                  Icon(
                    Icons.error_outline_rounded,
                    size: 56,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.retry), //l10n.retry
                  ),
                ],
              );
            }

            if (state.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(height: 100),
                  Icon(Icons.notifications_none_rounded, size: 64),
                  SizedBox(height: 12),
                  Text(
                    // 'Chưa có thông báo nào',
                    l10n.noNotifications,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                final item = state.items[index];

                return NotificationItem(
                  notification: item,
                  onTap: () async {
                    if (!item.isRead) {
                      await ref.read(notificationProvider.notifier).markAsRead(item.id);
                    }

                    if (context.mounted) {
                      context.push('/notifications/detail', extra: item.id);
                    }
                  },
                );
              },
            );

            // return ListView.builder(
            //   padding: const EdgeInsets.all(16),
            //   itemCount: state.items.length,
            //   itemBuilder: (context, index) {
            //     final item = state.items[index];
            //
            //     return Dismissible(
            //       key: Key(item.id.toString()),
            //       direction: DismissDirection.startToEnd, //vuốt trái → phải
            //       background: Container(
            //         decoration: BoxDecoration(
            //           color: Colors.red,
            //           borderRadius: BorderRadius.circular(12),
            //         ),
            //         padding: const EdgeInsets.symmetric(horizontal: 16),
            //         alignment: Alignment.centerLeft,
            //         child: const Icon(Icons.delete, color: Colors.white),
            //       ),
            //       confirmDismiss: (_) async {
            //         return await showDialog(
            //           context: context,
            //           builder: (_) => AlertDialog(
            //             title: const Text('Xóa thông báo?'),
            //             content: const Text('Bạn có chắc muốn xóa không?'),
            //             actions: [
            //               TextButton(
            //                 onPressed: () => Navigator.pop(context, false),
            //                 child: const Text('Hủy'),
            //               ),
            //               TextButton(
            //                 onPressed: () => Navigator.pop(context, true),
            //                 child: const Text('Xóa'),
            //               ),
            //             ],
            //           ),
            //         );
            //       },
            //       // để tạm đánh dấu đã đọc vì chưa có api xóa
            //       onDismissed: (_) async {
            //         await ref.read(notificationProvider.notifier).markAsRead(item.id);
            //       },
            //
            //       child: NotificationItem(
            //         notification: item,
            //         onTap: () async {
            //           if (!item.isRead) {
            //             await ref.read(notificationProvider.notifier).markAsRead(item.id);
            //           }
            //
            //           if (context.mounted) {
            //             context.push('/notifications/detail', extra: item.id);
            //           }
            //         },
            //       ),
            //     );
            //   },
            // );
          },
        ),
      ),
    );
  }
}
