import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/notification/presentation/bloc/notification_event.dart';
import 'package:volt/features/notification/presentation/bloc/notification_state.dart';
import 'package:volt/features/notification/repository/notification_repo.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc({required this.repository})
    : super(const NotificationState()) {
    on<LoadNotifications>(_onLoad);
    on<SearchNotifications>(_onSearch);
    on<ToggleNotificationSearch>(_onToggleSearch);
    on<SelectNotification>(_onSelect);
    on<OpenAuthorisedRelatedRecord>(_onOpenRelatedRecord);
    on<RefreshNotifications>(_onRefresh);
  }

  final NotificationRepo repository;

  Future<void> _onLoad(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    final notifications = await repository.getNotifications();
    if (emit.isDone) return;
    emit(state.copyWith(isLoading: false, notifications: notifications));
  }

  void _onSearch(SearchNotifications event, Emitter<NotificationState> emit) {
    emit(state.copyWith(query: event.query, clearMessage: true));
  }

  void _onToggleSearch(
    ToggleNotificationSearch event,
    Emitter<NotificationState> emit,
  ) {
    emit(
      state.copyWith(
        showSearch: event.showSearch,
        query: event.showSearch ? state.query : '',
        clearMessage: true,
      ),
    );
  }

  void _onSelect(SelectNotification event, Emitter<NotificationState> emit) {
    final exists = state.notifications.any(
      (item) => item.id == event.notificationId,
    );
    if (!exists) {
      emit(state.copyWith(message: 'NOTIFICATION_NOT_FOUND'));
      return;
    }
    emit(
      state.copyWith(
        selectedNotificationId: event.notificationId,
        clearMessage: true,
      ),
    );
  }

  void _onOpenRelatedRecord(
    OpenAuthorisedRelatedRecord event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(message: 'OPEN_RELATED_RECORD'));
  }

  Future<void> _onRefresh(
    RefreshNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    await repository.refreshNotifications();
    if (emit.isDone) return;
    final notifications = await repository.getNotifications();
    if (emit.isDone) return;
    emit(
      state.copyWith(
        isLoading: false,
        notifications: notifications,
        message: 'REFRESHED',
      ),
    );
  }
}
