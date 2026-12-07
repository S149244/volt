import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_event.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_state.dart';
import 'package:volt/features/unloading/repository/unloading_repo.dart';

class UnloadingBloc extends Bloc<UnloadingEvent, UnloadingState> {
  UnloadingBloc({required this.repository}) : super(const UnloadingState()) {
    on<UnloadingActionEvent>(_onAction);
  }

  final UnloadingRepo repository;

  Future<void> _onAction(
    UnloadingActionEvent event,
    Emitter<UnloadingState> emit,
  ) async {
    switch (event.action) {
      case UnloadingAction.openReview:
        final shipmentId = event.shipmentId;
        if (shipmentId == null || repository.shipmentById(shipmentId) == null) {
          return;
        }
        emit(
          state.copyWith(
            page: UnloadingPage.review,
            selectedShipmentId: shipmentId,
            remarks: '',
            decisionStatus: repository.decisionFor(shipmentId),
            clearMessage: true,
          ),
        );
      case UnloadingAction.updateRemarks:
        emit(state.copyWith(remarks: event.remarks ?? ''));
      case UnloadingAction.refreshDecision:
        final shipmentId = state.selectedShipmentId;
        if (shipmentId == null || state.isLoading) return;
        emit(state.copyWith(isLoading: true));
        final decision = await repository.refreshDecision(shipmentId);
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, decisionStatus: decision));
        }
      case UnloadingAction.acceptUnloading:
        await _submitDecision(state, emit, UnloadingDecisionStatus.accepted);
      case UnloadingAction.rejectUnloading:
        await _submitDecision(state, emit, UnloadingDecisionStatus.rejected);
      case UnloadingAction.backToActivity:
        emit(
          state.copyWith(
            page: UnloadingPage.activity,
            clearSelectedShipment: true,
            clearMessage: true,
          ),
        );
    }
  }

  Future<void> _submitDecision(
    UnloadingState current,
    Emitter<UnloadingState> emit,
    UnloadingDecisionStatus decision,
  ) async {
    final shipmentId = current.selectedShipmentId;
    if (shipmentId == null ||
        current.isLoading ||
        current.decisionStatus != UnloadingDecisionStatus.awaitingChecker) {
      return;
    }
    emit(current.copyWith(isLoading: true));
    final result = await repository.submitDecision(
      shipmentId: shipmentId,
      decision: decision,
      remarks: current.remarks,
    );
    if (!emit.isDone) {
      emit(state.copyWith(isLoading: false, decisionStatus: result));
    }
  }
}
