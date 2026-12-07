import 'package:equatable/equatable.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_state.dart';

class AssignedApprovalEvent extends Equatable {
  const AssignedApprovalEvent();

  @override
  List<Object?> get props => [];
}

enum AssignedApprovalAction {
  openRequest,
  backToInbox,
  viewEvidence,
  dismissEvidence,
  updateReason,
  requestApprove,
  requestReject,
  confirmDecision,
  cancelDecision,
  openSourceStatus,
  refreshStatus,
  refreshSourceStatus,
  refreshInbox,
}

class AssignedApprovalActionEvent extends AssignedApprovalEvent {
  const AssignedApprovalActionEvent(
    this.action, {
    this.value,
    this.decisionAction,
  });

  final AssignedApprovalAction action;
  final String? value;
  final AssignedDecisionAction? decisionAction;

  @override
  List<Object?> get props => [action, value, decisionAction];
}
