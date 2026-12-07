import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_event.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_state.dart';
import 'package:volt/features/vehiclePlacement/repository/vehicle_placement_repo.dart';

class VehiclePlacementBloc
    extends Bloc<VehiclePlacementEvent, VehiclePlacementState> {
  VehiclePlacementBloc({required this.repository})
    : super(const VehiclePlacementState()) {
    on<VehiclePlacementActionEvent>(_onAction);
  }

  final VehiclePlacementRepo repository;

  Future<void> _onAction(
    VehiclePlacementActionEvent event,
    Emitter<VehiclePlacementState> emit,
  ) async {
    switch (event.action) {
      case VehiclePlacementAction.openFilters:
        emit(state.copyWith(showFilters: true));
      case VehiclePlacementAction.selectFilter:
        final value = event.filterValue;
        if (value == null) {
          throw ArgumentError.value(
            value,
            'filterValue',
            'A filter value is required.',
          );
        }
        switch (event.filterName) {
          case 'transporter':
          case 'driver':
            emit(state.copyWith(transporter: value, showFilters: false));
          case 'date':
            emit(state.copyWith(date: value));
          default:
            throw ArgumentError.value(
              event.filterName,
              'filterName',
              'Unsupported vehicle placement filter.',
            );
        }
      case VehiclePlacementAction.applyFilters:
        emit(state.copyWith(showFilters: false));
      case VehiclePlacementAction.submitPlacement:
        emit(state.copyWith(isLoading: true, placementAcknowledged: false));
        await Future<void>.delayed(const Duration(seconds: 1));
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            placementAcknowledged: true,
            message: 'ACKNOWLEDGED',
          ),
        );
      case VehiclePlacementAction.backToOverview:
        emit(state.copyWith(message: 'DONE'));
      case VehiclePlacementAction.refreshStatus:
        emit(state.copyWith(isLoading: false));
    }
  }
}
