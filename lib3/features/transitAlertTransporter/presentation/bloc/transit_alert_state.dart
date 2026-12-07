class TransitAlertState {
  const TransitAlertState({
    this.isLoading = false,
    this.message,
    this.selectedRecord = 0,
    this.trackingOpened = false,
  });

  final bool isLoading;
  final String? message;
  final int selectedRecord;
  final bool trackingOpened;

  TransitAlertState copyWith({
    bool? isLoading,
    String? message,
    int? selectedRecord,
    bool? trackingOpened,
  }) {
    return TransitAlertState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      selectedRecord: selectedRecord ?? this.selectedRecord,
      trackingOpened: trackingOpened ?? this.trackingOpened,
    );
  }
}
