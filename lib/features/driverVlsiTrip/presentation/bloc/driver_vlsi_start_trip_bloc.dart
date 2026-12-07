import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_event.dart';
import 'package:volt/features/driverVlsiTrip/presentation/bloc/driver_vlsi_start_trip_state.dart';
import 'package:volt/features/driverVlsiTrip/repository/driver_vlsi_start_trip_repo.dart';

class DriverVlsiStartTripBloc
    extends Bloc<DriverVlsiStartTripEvent, DriverVlsiStartTripState> {
  DriverVlsiStartTripBloc({required this.repository})
    : super(const DriverVlsiStartTripState()) {
    on<DriverVlsiStartTripActionEvent>(_onAction);
  }

  final DriverVlsiStartTripRepo repository;

  Future<void> _onAction(
    DriverVlsiStartTripActionEvent event,
    Emitter<DriverVlsiStartTripState> emit,
  ) async {
    switch (event.action) {
      case DriverVlsiStartTripAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DriverVlsiStartTripAction.search:
        final query = event.value ?? '';
        emit(
          state.copyWith(
            query: query,
            hasMatches: repository.matchesQuery(query),
            clearMessage: true,
          ),
        );
      case DriverVlsiStartTripAction.updateOdometer:
        emit(state.copyWith(odometer: event.value ?? '', clearMessage: true));
      case DriverVlsiStartTripAction.previewPhoto:
        emit(state.copyWith(message: 'PREVIEW_PHOTO'));
      case DriverVlsiStartTripAction.retakePhoto:
        emit(state.copyWith(photoAttached: true, message: 'PHOTO_READY'));
      case DriverVlsiStartTripAction.removePhoto:
        emit(state.copyWith(photoAttached: false, clearMessage: true));
      case DriverVlsiStartTripAction.confirmStart:
        if (!repository.canStartTrip(
          odometer: state.odometer,
          photoAttached: state.photoAttached,
        )) {
          emit(state.copyWith(message: 'REQUIRED_EVIDENCE'));
          return;
        }
        emit(state.copyWith(message: 'CONFIRM'));
      case DriverVlsiStartTripAction.acknowledgeStart:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await repository.acknowledgeStart(
          odometer: state.odometer,
          photoAttached: state.photoAttached,
        );
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            startAcknowledged: true,
            clearMessage: true,
          ),
        );
      case DriverVlsiStartTripAction.cancelConfirmation:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
