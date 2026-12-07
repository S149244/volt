import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_event.dart';
import 'package:volt/features/driverActiveTrip/presentation/bloc/driver_active_trip_state.dart';
import 'package:volt/features/driverActiveTrip/repository/driver_active_trip_repo.dart';

class DriverActiveTripBloc
    extends Bloc<DriverActiveTripEvent, DriverActiveTripState> {
  DriverActiveTripBloc({required this.repository})
    : super(const DriverActiveTripState()) {
    on<DriverActiveTripActionEvent>(_onAction);
  }

  final DriverActiveTripRepo repository;

  void _onAction(
    DriverActiveTripActionEvent event,
    Emitter<DriverActiveTripState> emit,
  ) {
    switch (event.action) {
      case DriverActiveTripAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DriverActiveTripAction.search:
        emit(state.copyWith(query: event.query ?? '', clearMessage: true));
      case DriverActiveTripAction.openStops:
        emit(state.copyWith(showStops: !state.showStops, clearMessage: true));
      case DriverActiveTripAction.submitPod:
        emit(state.copyWith(message: 'POD'));
      case DriverActiveTripAction.togglePodStatus:
        emit(
          state.copyWith(
            showPodStatus: !state.showPodStatus,
            clearMessage: true,
          ),
        );
      case DriverActiveTripAction.toggleDocuments:
        emit(
          state.copyWith(
            showDocuments: !state.showDocuments,
            clearMessage: true,
          ),
        );
      case DriverActiveTripAction.openDestinationGateIn:
        emit(state.copyWith(message: 'GATE_IN'));
      case DriverActiveTripAction.openDestinationGateOut:
        emit(state.copyWith(message: 'GATE_OUT'));
      case DriverActiveTripAction.trackShipment:
        emit(state.copyWith(message: 'TRACK'));
      case DriverActiveTripAction.reportIssue:
        emit(state.copyWith(message: 'ISSUE'));
    }
  }
}
