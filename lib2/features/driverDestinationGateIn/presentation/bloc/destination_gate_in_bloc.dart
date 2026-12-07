import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_event.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_state.dart';
import 'package:volt/features/driverDestinationGateIn/repository/destination_gate_in_repo.dart';

class DestinationGateInBloc
    extends Bloc<DestinationGateInEvent, DestinationGateInState> {
  DestinationGateInBloc({required this.repository})
    : super(const DestinationGateInState()) {
    on<DestinationGateInActionEvent>(_onAction);
  }

  final DestinationGateInRepo repository;

  Future<void> _onAction(
    DestinationGateInActionEvent event,
    Emitter<DestinationGateInState> emit,
  ) async {
    switch (event.action) {
      case DestinationGateInAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DestinationGateInAction.search:
        emit(state.copyWith(query: event.value ?? '', clearMessage: true));
      case DestinationGateInAction.enterPin:
        emit(
          state.copyWith(
            pin: (event.value ?? '').replaceAll(RegExp(r'\D'), ''),
            clearMessage: true,
          ),
        );
      case DestinationGateInAction.recordArrival:
        emit(state.copyWith(arrivalRecorded: true, clearMessage: true));
      case DestinationGateInAction.validateGateIn:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        final isValid = await repository.validatePin(state.pin);
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            gateInAcknowledged: isValid,
            message: isValid ? null : 'INVALID_PIN',
          ),
        );
    }
  }
}
