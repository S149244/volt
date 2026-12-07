import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_event.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_state.dart';
import 'package:volt/features/driverDestinationGateOut/repository/destination_gate_out_repo.dart';

class DestinationGateOutBloc
    extends Bloc<DestinationGateOutEvent, DestinationGateOutState> {
  DestinationGateOutBloc({required this.repository})
    : super(const DestinationGateOutState()) {
    on<DestinationGateOutActionEvent>(_onAction);
  }

  final DestinationGateOutRepo repository;

  Future<void> _onAction(
    DestinationGateOutActionEvent event,
    Emitter<DestinationGateOutState> emit,
  ) async {
    switch (event.action) {
      case DestinationGateOutAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DestinationGateOutAction.search:
        emit(state.copyWith(query: event.value ?? '', clearMessage: true));
      case DestinationGateOutAction.tapPin:
        emit(
          state.copyWith(
            pin: state.pin == '123456' ? '000000' : '123456',
            clearMessage: true,
          ),
        );
      case DestinationGateOutAction.validatePin:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        final isValid = await repository.validateSamplePin(state.pin);
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            message: isValid ? 'CONFIRM' : 'INVALID_PIN',
          ),
        );
      case DestinationGateOutAction.confirmGateOut:
        emit(
          state.copyWith(
            gateOutAcknowledged: true,
            isLoading: false,
            clearMessage: true,
          ),
        );
      case DestinationGateOutAction.cancelConfirmation:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
