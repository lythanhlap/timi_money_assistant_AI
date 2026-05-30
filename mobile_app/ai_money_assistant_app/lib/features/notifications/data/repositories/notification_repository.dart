import '../datasources/notification_remote_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  const NotificationRepository(this.remoteDataSource);

  Future<List<NotificationModel>> getAll() {
    return remoteDataSource.getAll();
  }

  Future<NotificationModel> getById(int id) {
    return remoteDataSource.getById(id);
  }

  Future<NotificationModel> markAsRead(int id) {
    return remoteDataSource.markAsRead(id);
  }

  Future<Map<String, dynamic>> sendReminder({String? title, String? content}) {
    return remoteDataSource.sendReminder(title: title, content: content);
  }

  Future<Map<String, dynamic>> sendBudgetWarning({String? title, String? content}) {
    return remoteDataSource.sendBudgetWarning(title: title, content: content);
  }

  Future<Map<String, dynamic>> sendBudgetExceeded({String? title, String? content}) {
    return remoteDataSource.sendBudgetExceeded(title: title, content: content);
  }
}
