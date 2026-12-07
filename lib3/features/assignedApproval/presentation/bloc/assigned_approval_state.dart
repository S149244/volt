enum AssignedApprovalPage { inbox, detail, sourceStatus }

enum AssignedDecisionStatus { none, awaitingAcknowledgement, acknowledged }

enum AssignedDecisionAction { approve, reject }

class AssignedApprovalState {
  const AssignedApprovalState({
    this.isLoading = false,
    this.message,
    this.page = AssignedApprovalPage.inbox,
    this.hasAssignedRequest = true,
    this.approverReason = '',
    this.showReasonError = false,
    this.confirmationAction,
    this.showEvidenceDialog = false,
    this.decisionStatus = AssignedDecisionStatus.none,
  });

  final bool isLoading;
  final String? message;
  final AssignedApprovalPage page;
  final bool hasAssignedRequest;
  final String approverReason;
  final bool showReasonError;
  final AssignedDecisionAction? confirmationAction;
  final bool showEvidenceDialog;
  final AssignedDecisionStatus decisionStatus;

  bool get canChooseDecision =>
      !isLoading && (!showReasonError || approverReason.trim().isNotEmpty);

  AssignedApprovalState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    AssignedApprovalPage? page,
    bool? hasAssignedRequest,
    String? approverReason,
    bool? showReasonError,
    AssignedDecisionAction? confirmationAction,
    bool clearConfirmationAction = false,
    bool? showEvidenceDialog,
    AssignedDecisionStatus? decisionStatus,
  }) {
    return AssignedApprovalState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      hasAssignedRequest: hasAssignedRequest ?? this.hasAssignedRequest,
      approverReason: approverReason ?? this.approverReason,
      showReasonError: showReasonError ?? this.showReasonError,
      confirmationAction: clearConfirmationAction
          ? null
          : confirmationAction ?? this.confirmationAction,
      showEvidenceDialog: showEvidenceDialog ?? this.showEvidenceDialog,
      decisionStatus: decisionStatus ?? this.decisionStatus,
    );
  }
}
