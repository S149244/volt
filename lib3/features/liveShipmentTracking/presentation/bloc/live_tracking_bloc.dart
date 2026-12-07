import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_event.dart';
import 'package:volt/features/liveShipmentTracking/presentation/bloc/live_tracking_state.dart';
import 'package:volt/features/liveShipmentTracking/repository/live_tracking_repo.dart';

class LiveTrackingBloc extends Bloc<LiveTrackingEvent, LiveTrackingState> {
  LiveTrackingBloc({required this.repository})
    : super(const LiveTrackingState()) {
    on<ToggleLiveTrackingSearch>(_onToggleSearch);
    on<SearchLiveTracking>(_onSearch);
    on<RefreshLiveTracking>(_onRefresh);
  }

  final LiveTrackingRepo repository;

  void _onToggleSearch(
    ToggleLiveTrackingSearch event,
    Emitter<LiveTrackingState> emit,
  ) {
    emit(
      state.copyWith(
        showSearch: event.showSearch,
        query: event.showSearch ? state.query : '',
        clearMessage: true,
      ),
    );
  }

  void _onSearch(SearchLiveTracking event, Emitter<LiveTrackingState> emit) {
    emit(state.copyWith(query: event.query, clearMessage: true));
  }

  Future<void> _onRefresh(
    RefreshLiveTracking event,
    Emitter<LiveTrackingState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    final update = await repository.refreshTracking();
    if (emit.isDone) return;
    emit(
      state.copyWith(
        isLoading: false,
        lastUpdated: update.lastUpdated,
        nextUpdate: update.nextUpdate,
        message: 'REFRESHED',
      ),
    );
  }
}
