import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_event.dart';
import 'package:volt/features/completeShipment/presentation/bloc/complete_shipment_state.dart';
import 'package:volt/features/completeShipment/repository/complete_shipment_repo.dart';

class CompleteShipmentBloc
    extends Bloc<CompleteShipmentEvent, CompleteShipmentState> {
  CompleteShipmentBloc({required this.repository})
    : super(const CompleteShipmentState()) {
    on<CompleteShipmentActionEvent>(_onAction);
  }

  final CompleteShipmentRepo repository;

  Future<void> _onAction(
    CompleteShipmentActionEvent event,
    Emitter<CompleteShipmentState> emit,
  ) async {
    switch (event.action) {
      case CompleteShipmentAction.openFilters:
        emit(state.copyWith(showFilters: !state.showFilters));
      case CompleteShipmentAction.selectFilter:
        final value = event.filterValue;
        if (value == null) {
          throw ArgumentError.value(
            value,
            'filterValue',
            'A search value is required.',
          );
        }
        emit(state.copyWith(searchQuery: value));
      case CompleteShipmentAction.applyFilters:
        emit(state.copyWith(showFilters: false));
      case CompleteShipmentAction.openShipment:
        emit(state.copyWith(showDetails: true));
      case CompleteShipmentAction.refreshHistory:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!emit.isDone) emit(state.copyWith(isLoading: false));
      case CompleteShipmentAction.backToOverview:
        if (state.showDetails) {
          emit(state.copyWith(showDetails: false));
        } else {
          emit(state.copyWith(message: 'DONE'));
        }
    }
  }
}
