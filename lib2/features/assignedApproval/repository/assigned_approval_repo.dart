class AssignedApprovalRepo {
  String? _submittedAction;
  String? _submittedReason;

  Future<void> submitDecision({
    required String action,
    required String reason,
  }) async {
    if (action != 'approve' && action != 'reject') {
      throw ArgumentError.value(action, 'action', 'Unsupported decision');
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'A reason is required');
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _submittedAction = action;
    _submittedReason = reason.trim();
  }

  Future<bool> refreshDecisionStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _submittedAction != null && _submittedReason != null;
  }

  Future<bool> refreshInbox({
    required bool hasAssignedRequest,
    required bool decisionAcknowledged,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return hasAssignedRequest && !decisionAcknowledged;
  }

  Future<void> refreshSourceStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
