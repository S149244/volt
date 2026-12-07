import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_event.dart';
import 'package:volt/features/dristributorDestinationGateIn/presentation/bloc/distributor_gate_in_state.dart';
import 'package:volt/features/dristributorDestinationGateIn/repository/distributor_gate_in_repo.dart';

class DistributorGateInBloc
    extends Bloc<DistributorGateInEvent, DistributorGateInState> {
  DistributorGateInBloc({required this.repository, required this.shipmentId})
    : super(const DistributorGateInState()) {
    on<DistributorGateInActionEvent>(_onAction);
  }

  final DistributorGateInRepo repository;
  final String shipmentId;

  Future<void> _onAction(
    DistributorGateInActionEvent event,
    Emitter<DistributorGateInState> emit,
  ) async {
    switch (event.action) {
      case DistributorGateInAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case DistributorGateInAction.search:
        emit(state.copyWith(query: event.value ?? '', clearMessage: true));
      case DistributorGateInAction.toggleGateInPin:
        emit(
          state.copyWith(
            gateInPinVisible: !state.gateInPinVisible,
            clearMessage: true,
          ),
        );
      case DistributorGateInAction.toggleGateOutPin:
        emit(
          state.copyWith(
            gateOutPinVisible: !state.gateOutPinVisible,
            clearMessage: true,
          ),
        );
      case DistributorGateInAction.copyGateInPin:
        final pin = await repository.getGateInPin(shipmentId);
        if (emit.isDone) return;
        emit(state.copyWith(message: 'COPY_GATE_IN:$pin'));
      case DistributorGateInAction.copyGateOutPin:
        final pin = await repository.getGateOutPin(shipmentId);
        if (emit.isDone) return;
        emit(state.copyWith(message: 'COPY_GATE_OUT:$pin'));
      case DistributorGateInAction.shareApplicablePin:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        final pin = event.value == 'gateOut'
            ? await repository.getGateOutPin(shipmentId)
            : await repository.getGateInPin(shipmentId);
        final shared = await repository.shareApplicablePin(
          shipmentId: shipmentId,
          pin: pin,
        );
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            message: shared ? 'PIN_SHARED' : 'PIN_SHARE_FAILED',
          ),
        );
    }
  }
}
