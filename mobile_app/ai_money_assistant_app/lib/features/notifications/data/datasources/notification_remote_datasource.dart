import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/notification_model.dart';

class NotificationRemoteDataSource {
  final Dio dio;

  const NotificationRemoteDataSource(this.dio);

  Future<List<NotificationModel>> getAll() async {
    final response = await dio.get(ApiConstants.notifications);
    final data = response.data['data'] as List<dynamic>? ?? [];

    return data
        .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<NotificationModel> getById(int id) async {
    final response = await dio.get('${ApiConstants.notifications}/$id');
    return NotificationModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<NotificationModel> markAsRead(int id) async {
    final response = await dio.patch('${ApiConstants.notifications}/$id/read');
    return NotificationModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> sendReminder({String? title, String? content}) async {
    final response = await dio.post(
      '${ApiConstants.notifications}/reminder',
      data: {
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (content != null && content.trim().isNotEmpty) 'content': content.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  Future<Map<String, dynamic>> sendBudgetWarning({String? title, String? content}) async {
    final response = await dio.post(
      '${ApiConstants.notifications}/budget-warning',
      data: {
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (content != null && content.trim().isNotEmpty) 'content': content.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }

  Future<Map<String, dynamic>> sendBudgetExceeded({String? title, String? content}) async {
    final response = await dio.post(
      '${ApiConstants.notifications}/budget-exceeded',
      data: {
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (content != null && content.trim().isNotEmpty) 'content': content.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data['data'] as Map);
  }
}
