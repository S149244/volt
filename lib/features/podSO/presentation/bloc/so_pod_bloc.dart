import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_event.dart';
import 'package:volt/features/podSO/presentation/bloc/so_pod_state.dart';
import 'package:volt/features/podSO/repository/so_pod_repo.dart';

class SoPodBloc extends Bloc<SoPodEvent, SoPodState> {
  SoPodBloc({required this.repository}) : super(const SoPodState()) {
    on<SoPodActionEvent>(_onAction);
  }

  final SoPodRepo repository;

  Future<void> _onAction(
    SoPodActionEvent event,
    Emitter<SoPodState> emit,
  ) async {
    switch (event.action) {
      case SoPodAction.openFilters:
        emit(state.copyWith(showFilters: true));
      case SoPodAction.selectFilter:
        final value = event.filterValue;
        if (value == null) {
          throw ArgumentError.value(
            value,
            'filterValue',
            'A filter value is required.',
          );
        }
        switch (event.filterName) {
          case 'plant':
            emit(state.copyWith(plant: value));
          case 'transporter':
            emit(state.copyWith(transporter: value));
          case 'shipment':
            emit(state.copyWith(shipment: value));
          case 'date':
            emit(state.copyWith(date: value));
          default:
            throw ArgumentError.value(
              event.filterName,
              'filterName',
              'Unsupported POD filter.',
            );
        }
      case SoPodAction.applyFilters:
        emit(state.copyWith(showFilters: false, filtersApplied: true));
      case SoPodAction.backToOverview:
        emit(state.copyWith(message: 'DONE'));
      case SoPodAction.refreshStatus:
        emit(state.copyWith(isLoading: false));
    }
  }
}
