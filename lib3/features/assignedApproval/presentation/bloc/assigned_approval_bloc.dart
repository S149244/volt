import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_event.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_state.dart';
import 'package:volt/features/assignedApproval/repository/assigned_approval_repo.dart';

class AssignedApprovalBloc
    extends Bloc<AssignedApprovalEvent, AssignedApprovalState> {
  AssignedApprovalBloc({
    required this.repository,
    AssignedApprovalState initialState = const AssignedApprovalState(),
  }) : super(initialState) {
    on<AssignedApprovalActionEvent>(_onAction);
  }

  final AssignedApprovalRepo repository;

  Future<void> _onAction(
    AssignedApprovalActionEvent event,
    Emitter<AssignedApprovalState> emit,
  ) async {
    switch (event.action) {
      case AssignedApprovalAction.openRequest:
        emit(state.copyWith(page: AssignedApprovalPage.detail));
      case AssignedApprovalAction.backToInbox:
        emit(state.copyWith(page: AssignedApprovalPage.inbox));
      case AssignedApprovalAction.viewEvidence:
        emit(state.copyWith(showEvidenceDialog: true));
      case AssignedApprovalAction.dismissEvidence:
        emit(state.copyWith(showEvidenceDialog: false));
      case AssignedApprovalAction.updateReason:
        final reason = event.value ?? '';
        emit(
          state.copyWith(
            approverReason: reason,
            showReasonError: state.showReasonError && reason.trim().isEmpty,
          ),
        );
      case AssignedApprovalAction.requestApprove:
        _requestDecision(AssignedDecisionAction.approve, emit);
      case AssignedApprovalAction.requestReject:
        _requestDecision(AssignedDecisionAction.reject, emit);
      case AssignedApprovalAction.confirmDecision:
        final decision = state.confirmationAction;
        if (decision == null || state.approverReason.trim().isEmpty) return;
        emit(state.copyWith(isLoading: true, clearConfirmationAction: true));
        await repository.submitDecision(
          action: decision.name,
          reason: state.approverReason.trim(),
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              decisionStatus: AssignedDecisionStatus.awaitingAcknowledgement,
            ),
          );
        }
      case AssignedApprovalAction.cancelDecision:
        emit(state.copyWith(clearConfirmationAction: true));
      case AssignedApprovalAction.openSourceStatus:
        emit(state.copyWith(page: AssignedApprovalPage.sourceStatus));
      case AssignedApprovalAction.refreshStatus:
        if (state.decisionStatus == AssignedDecisionStatus.none) return;
        emit(state.copyWith(isLoading: true));
        final acknowledged = await repository.refreshDecisionStatus();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              hasAssignedRequest: acknowledged
                  ? false
                  : state.hasAssignedRequest,
              decisionStatus: acknowledged
                  ? AssignedDecisionStatus.acknowledged
                  : AssignedDecisionStatus.awaitingAcknowledgement,
            ),
          );
        }
      case AssignedApprovalAction.refreshSourceStatus:
        emit(state.copyWith(isLoading: true));
        await repository.refreshSourceStatus();
        if (!emit.isDone) emit(state.copyWith(isLoading: false));
      case AssignedApprovalAction.refreshInbox:
        emit(state.copyWith(isLoading: true));
        final hasAssignedRequest = await repository.refreshInbox(
          hasAssignedRequest: state.hasAssignedRequest,
          decisionAcknowledged:
              state.decisionStatus == AssignedDecisionStatus.acknowledged,
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              page: AssignedApprovalPage.inbox,
              hasAssignedRequest: hasAssignedRequest,
            ),
          );
        }
    }
  }

  void _requestDecision(
    AssignedDecisionAction action,
    Emitter<AssignedApprovalState> emit,
  ) {
    if (state.isLoading ||
        state.decisionStatus != AssignedDecisionStatus.none) {
      return;
    }
    if (state.approverReason.trim().isEmpty) {
      emit(state.copyWith(showReasonError: true));
      return;
    }
    emit(state.copyWith(confirmationAction: action, showReasonError: false));
  }
}
