enum OtmQuantityDecision {
  reviewPending,
  acknowledgedClearance,
  rejected,
  unavailable,
}

class QualityMismatchState {
  const QualityMismatchState({
    this.isLoading = false,
    this.message,
    this.physicalQuantity = 117,
    this.showMismatchAlert = true,
    this.showMeasurementEntry = false,
    this.otmDecision = OtmQuantityDecision.reviewPending,
    this.clearanceConfirmedAt,
  });

  final bool isLoading;
  final String? message;
  final int physicalQuantity;
  final bool showMismatchAlert;
  final bool showMeasurementEntry;
  final OtmQuantityDecision otmDecision;
  final String? clearanceConfirmedAt;

  bool get isClearanceConfirmed =>
      otmDecision == OtmQuantityDecision.acknowledgedClearance;

  QualityMismatchState copyWith({
    bool? isLoading,
    String? message,
    bool? showMismatchAlert,
    bool? showMeasurementEntry,
    int? physicalQuantity,
    OtmQuantityDecision? otmDecision,
    String? clearanceConfirmedAt,
    bool clearClearanceConfirmedAt = false,
  }) {
    return QualityMismatchState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      physicalQuantity: physicalQuantity ?? this.physicalQuantity,
      showMismatchAlert: showMismatchAlert ?? this.showMismatchAlert,
      showMeasurementEntry: showMeasurementEntry ?? this.showMeasurementEntry,
      otmDecision: otmDecision ?? this.otmDecision,
      clearanceConfirmedAt: clearClearanceConfirmedAt
          ? null
          : clearanceConfirmedAt ?? this.clearanceConfirmedAt,
    );
  }
}
