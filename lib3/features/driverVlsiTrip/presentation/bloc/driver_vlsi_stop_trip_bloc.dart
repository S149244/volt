import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_event.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_stop_trip_state.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_stop_trip_repo.dart';

class DriverVlsiStopTripBloc
    extends Bloc<DriverVlsiStopTripEvent, DriverVlsiStopTripState> {
  DriverVlsiStopTripBloc({required this.repository})
    : super(const DriverVlsiStopTripState()) {
    on<DriverVlsiStopTripActionEvent>(_onAction);
  }

  final DriverVlsiStopTripRepo repository;

  Future<void> _onAction(
    DriverVlsiStopTripActionEvent event,
    Emitter<DriverVlsiStopTripState> emit,
  ) async {
    switch (event.action) {
      case DriverVlsiStopTripAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DriverVlsiStopTripAction.search:
        final query = event.value ?? '';
        emit(
          state.copyWith(
            query: query,
            hasMatches: repository.matchesQuery(query),
            clearMessage: true,
          ),
        );
      case DriverVlsiStopTripAction.openFirstDropGateIn:
        emit(state.copyWith(message: 'FIRST_DROP_GATE_IN'));
      case DriverVlsiStopTripAction.markFirstDropGateInComplete:
        emit(state.copyWith(firstDropGateInComplete: true, clearMessage: true));
      case DriverVlsiStopTripAction.startFinalStop:
        emit(state.copyWith(finalStopStarted: true, clearMessage: true));
      case DriverVlsiStopTripAction.updateFinalOdometer:
        emit(
          state.copyWith(finalOdometer: event.value ?? '', clearMessage: true),
        );
      case DriverVlsiStopTripAction.captureFinalOdometerPhoto:
        emit(
          state.copyWith(finalOdometerPhotoCaptured: true, clearMessage: true),
        );
      case DriverVlsiStopTripAction.viewFinalOdometerEvidence:
        emit(state.copyWith(message: 'FINAL_ODOMETER_EVIDENCE'));
      case DriverVlsiStopTripAction.validateFinalStop:
        if (!repository.canConfirmFinalStop(
          odometer: state.finalOdometer,
          photoCaptured: state.finalOdometerPhotoCaptured,
        )) {
          emit(state.copyWith(message: 'FINAL_STOP_REQUIREMENTS'));
          return;
        }
        emit(state.copyWith(isLoading: true, clearMessage: true));
        final isValid = await repository.validateFinalStopPrerequisites();
        if (emit.isDone) return;
        if (!isValid) {
          emit(
            state.copyWith(
              isLoading: false,
              message: 'FINAL_STOP_SOURCE_VALIDATION_FAILED',
            ),
          );
          return;
        }
        emit(state.copyWith(isLoading: false));
        emit(state.copyWith(message: 'CONFIRM_FINAL_STOP'));
      case DriverVlsiStopTripAction.confirmFinalStop:
        emit(
          state.copyWith(
            finalStopComplete: true,
            isLoading: false,
            clearMessage: true,
          ),
        );
      case DriverVlsiStopTripAction.cancelFinalStopConfirmation:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
