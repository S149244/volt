import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_event.dart';
import 'package:volt/features/driverTripSummary/presentation/bloc/driver_trip_summary_state.dart';
import 'package:volt/features/driverTripSummary/repository/driver_trip_summary_repo.dart';

class DriverTripSummaryBloc
    extends Bloc<DriverTripSummaryEvent, DriverTripSummaryState> {
  DriverTripSummaryBloc({required this.repository})
    : super(const DriverTripSummaryState()) {
    on<DriverTripSummaryActionEvent>(_onAction);
  }

  final DriverTripSummaryRepo repository;

  void _onAction(
    DriverTripSummaryActionEvent event,
    Emitter<DriverTripSummaryState> emit,
  ) {
    switch (event.action) {
      case DriverTripSummaryAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DriverTripSummaryAction.search:
        final query = event.value ?? '';
        emit(
          state.copyWith(
            query: query,
            hasMatches: repository.matchesQuery(query),
            clearMessage: true,
          ),
        );
      case DriverTripSummaryAction.viewPodStatus:
        emit(state.copyWith(message: 'POD_STATUS'));
      case DriverTripSummaryAction.backHome:
        emit(state.copyWith(message: 'HOME'));
    }
  }
}
