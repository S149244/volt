import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_event.dart';
import 'package:volt/features/driverCurrentTrip/presentation/bloc/driver_current_trip_state.dart';
import 'package:volt/features/driverCurrentTrip/repository/driver_current_trip_repo.dart';

class DriverCurrentTripBloc
    extends Bloc<DriverCurrentTripEvent, DriverCurrentTripState> {
  DriverCurrentTripBloc({required this.repository})
    : super(const DriverCurrentTripState()) {
    on<DriverCurrentTripActionEvent>(_onAction);
  }

  final DriverCurrentTripRepo repository;

  void _onAction(
    DriverCurrentTripActionEvent event,
    Emitter<DriverCurrentTripState> emit,
  ) {
    switch (event.action) {
      case DriverCurrentTripAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch));
      case DriverCurrentTripAction.search:
        emit(state.copyWith(query: event.query ?? ''));
      case DriverCurrentTripAction.viewActiveTrip:
        emit(state.copyWith(message: 'ACTIVE_TRIP'));
    }
  }
}
