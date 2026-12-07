enum UnloadingPage { activity, review }

enum UnloadingDecisionStatus { awaitingChecker, accepted, rejected }

class UnloadingState {
  const UnloadingState({
    this.isLoading = false,
    this.message,
    this.page = UnloadingPage.activity,
    this.selectedShipmentId,
    this.remarks = '',
    this.decisionStatus = UnloadingDecisionStatus.awaitingChecker,
  });

  final bool isLoading;
  final String? message;
  final UnloadingPage page;
  final String? selectedShipmentId;
  final String remarks;
  final UnloadingDecisionStatus decisionStatus;

  UnloadingState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    UnloadingPage? page,
    String? selectedShipmentId,
    bool clearSelectedShipment = false,
    String? remarks,
    UnloadingDecisionStatus? decisionStatus,
  }) {
    return UnloadingState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      selectedShipmentId: clearSelectedShipment
          ? null
          : selectedShipmentId ?? this.selectedShipmentId,
      remarks: remarks ?? this.remarks,
      decisionStatus: decisionStatus ?? this.decisionStatus,
    );
  }
}
