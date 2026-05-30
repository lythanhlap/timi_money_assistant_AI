import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notification_provider.dart';

class NotificationDetailScreen extends ConsumerStatefulWidget {
  const NotificationDetailScreen({
    super.key,
    required this.notificationId,
  });

  final int notificationId;

  @override
  ConsumerState<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends ConsumerState<NotificationDetailScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final notifier = ref.read(notificationProvider.notifier);
      await notifier.getDetail(widget.notificationId);
      await notifier.markAsRead(widget.notificationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);
    final item = state.selected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết thông báo'),
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && item == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && item == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (item == null) {
            return const Center(child: Text('Không tìm thấy thông báo'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: _colorByType(item.type).withValues(alpha: 0.14),
                    child: Icon(
                      _iconByType(item.type),
                      color: _colorByType(item.type),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labelByType(item.type),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                item.content,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              Text(
                _formatDate(item.createdAt ?? item.sentAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }

  IconData _iconByType(String type) {
    switch (type) {
      case 'budget_warning':
        return Icons.warning_amber_rounded;
      case 'budget_exceeded':
        return Icons.error_outline_rounded;
      case 'reminder':
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _colorByType(String type) {
    switch (type) {
      case 'budget_warning':
        return Colors.orange;
      case 'budget_exceeded':
        return Colors.redAccent;
      case 'reminder':
      default:
        return Colors.blueAccent;
    }
  }

  String _labelByType(String type) {
    switch (type) {
      case 'budget_warning':
        return 'Cảnh báo ngân sách';
      case 'budget_exceeded':
        return 'Vượt ngân sách';
      case 'reminder':
      default:
        return 'Nhắc nhở';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final d = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }
}
