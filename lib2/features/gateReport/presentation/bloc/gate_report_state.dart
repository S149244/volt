enum GateReportPage {
  overview,
  findShipment,
  preEntryChecklist,
  reportedAtGate,
}

enum GateReportSearchStatus {
  idle,
  searching,
  found,
  noMatches,
  multipleMatches,
  shipmentUnavailable,
  notEligibleNoOutOfPlantRecord,
  notEligibleMilestonePending,
}

enum GateReportProgress {
  ready,
  submitting,
  middlewarePending,
  acknowledged,
  rejected,
}

class GateReportState {
  const GateReportState({
    this.isLoading = false,
    this.message,
    this.page = GateReportPage.overview,
    this.searchQuery = '',
    this.searchClearToken = 0,
    this.searchStatus = GateReportSearchStatus.idle,
    this.selectedShipment = 'SHP-100245',
    this.checklistRequiresRecheck = false,
    this.isConfirmationVisible = false,
    this.isRejectionConfirmationVisible = false,
    this.progress = GateReportProgress.ready,
  });

  final bool isLoading;
  final String? message;
  final GateReportPage page;
  final String searchQuery;
  final int searchClearToken;
  final GateReportSearchStatus searchStatus;
  final String selectedShipment;
  final bool checklistRequiresRecheck;
  final bool isConfirmationVisible;
  final bool isRejectionConfirmationVisible;
  final GateReportProgress progress;

  bool get canReportAtGate =>
      !checklistRequiresRecheck && progress == GateReportProgress.ready;

  GateReportState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    GateReportPage? page,
    String? searchQuery,
    int? searchClearToken,
    GateReportSearchStatus? searchStatus,
    String? selectedShipment,
    bool? checklistRequiresRecheck,
    bool? isConfirmationVisible,
    bool? isRejectionConfirmationVisible,
    GateReportProgress? progress,
  }) {
    return GateReportState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      searchClearToken: searchClearToken ?? this.searchClearToken,
      searchStatus: searchStatus ?? this.searchStatus,
      selectedShipment: selectedShipment ?? this.selectedShipment,
      checklistRequiresRecheck:
          checklistRequiresRecheck ?? this.checklistRequiresRecheck,
      isConfirmationVisible:
          isConfirmationVisible ?? this.isConfirmationVisible,
      isRejectionConfirmationVisible:
          isRejectionConfirmationVisible ?? this.isRejectionConfirmationVisible,
      progress: progress ?? this.progress,
    );
  }
}
