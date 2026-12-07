import 'package:volt/features/notification/repository/notification_repo.dart';

class NotificationState {
  const NotificationState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.notifications = const [],
    this.selectedNotificationId = 'pod-status',
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final List<NotificationItem> notifications;
  final String selectedNotificationId;

  List<NotificationItem> get filteredNotifications {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return notifications;
    return notifications
        .where(
          (item) =>
              '${item.status} ${item.title} ${item.reference} ${item.details}'
                  .toLowerCase()
                  .contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  NotificationState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    List<NotificationItem>? notifications,
    String? selectedNotificationId,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      notifications: notifications ?? this.notifications,
      selectedNotificationId:
          selectedNotificationId ?? this.selectedNotificationId,
    );
  }
}
