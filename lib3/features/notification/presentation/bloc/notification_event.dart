import 'package:equatable/equatable.dart';

class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotifications extends NotificationEvent {
  const LoadNotifications();
}

class SearchNotifications extends NotificationEvent {
  const SearchNotifications(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class ToggleNotificationSearch extends NotificationEvent {
  const ToggleNotificationSearch(this.showSearch);

  final bool showSearch;

  @override
  List<Object?> get props => [showSearch];
}

class SelectNotification extends NotificationEvent {
  const SelectNotification(this.notificationId);

  final String notificationId;

  @override
  List<Object?> get props => [notificationId];
}

class OpenAuthorisedRelatedRecord extends NotificationEvent {
  const OpenAuthorisedRelatedRecord();
}

class RefreshNotifications extends NotificationEvent {
  const RefreshNotifications();
}
