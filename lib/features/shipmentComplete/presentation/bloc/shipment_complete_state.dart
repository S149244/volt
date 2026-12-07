class ShipmentCompleteState {
  const ShipmentCompleteState({
    this.isLoading = false,
    this.message,
    this.selectedRecord = 0,
    this.showDetail = false,
    this.showTracking = false,
    this.showPodStatus = false,
    this.showRelatedDocuments = false,
  });

  final bool isLoading;
  final String? message;
  final int selectedRecord;
  final bool showDetail;
  final bool showTracking;
  final bool showPodStatus;
  final bool showRelatedDocuments;

  ShipmentCompleteState copyWith({
    bool? isLoading,
    String? message,
    int? selectedRecord,
    bool? showDetail,
    bool? showTracking,
    bool? showPodStatus,
    bool? showRelatedDocuments,
  }) {
    return ShipmentCompleteState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      selectedRecord: selectedRecord ?? this.selectedRecord,
      showDetail: showDetail ?? this.showDetail,
      showTracking: showTracking ?? this.showTracking,
      showPodStatus: showPodStatus ?? this.showPodStatus,
      showRelatedDocuments: showRelatedDocuments ?? this.showRelatedDocuments,
    );
  }
}
