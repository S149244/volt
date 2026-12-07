enum GateInPage { taskList, record, weightCapture }

enum GateInWeightSource { weighbridge, unavailable, manualFallback }

enum GateInWeightField { tare, gross }

enum GateInProgress { ready, submitting, awaitingOtm, acknowledged }

class GateInState {
  const GateInState({
    this.isLoading = false,
    this.message,
    this.page = GateInPage.taskList,
    this.searchQuery = '',
    this.searchClearToken = 0,
    this.selectedWeightField = GateInWeightField.tare,
    this.weightSource = GateInWeightSource.weighbridge,
    this.tareWeightDraft = '8420',
    this.grossWeightDraft = '10580',
    this.savedTareWeight = '8420',
    this.savedTareCapturedAt = '13 Nov 2026, 08:42 IST',
    this.savedGrossWeight = '10580',
    this.savedGrossCapturedAt = '13 Nov 2026, 08:42 IST',
    this.reason = '',
    this.savedReason = '',
    this.savedGrossReason = '',
    this.weighbridgeReadingsRefreshed = false,
    this.isConfirmationVisible = false,
    this.progress = GateInProgress.ready,
    this.manualFallbackAuthorized = true,
  });

  final bool isLoading;
  final String? message;
  final GateInPage page;
  final String searchQuery;
  final int searchClearToken;
  final GateInWeightField selectedWeightField;
  final GateInWeightSource weightSource;
  final String tareWeightDraft;
  final String grossWeightDraft;
  final String savedTareWeight;
  final String savedTareCapturedAt;
  final String savedGrossWeight;
  final String savedGrossCapturedAt;
  final String reason;
  final String savedReason;
  final String savedGrossReason;
  final bool weighbridgeReadingsRefreshed;
  final bool isConfirmationVisible;
  final GateInProgress progress;
  final bool manualFallbackAuthorized;

  int? get parsedTareWeight =>
      int.tryParse(tareWeightDraft.replaceAll(',', '').trim());

  int? get parsedGrossWeightDraft =>
      int.tryParse(grossWeightDraft.replaceAll(',', '').trim());

  int? get parsedGrossWeight =>
      int.tryParse(savedGrossWeight.replaceAll(',', '').trim());

  int? get parsedSavedTareWeight =>
      int.tryParse(savedTareWeight.replaceAll(',', '').trim());

  int? get parsedWeight => selectedWeightField == GateInWeightField.tare
      ? parsedTareWeight
      : parsedGrossWeightDraft;

  bool get isWeightValid => (parsedWeight ?? 0) > 0;
  bool get isTareWeightValid => (parsedSavedTareWeight ?? 0) > 0;
  bool get isGrossWeightValid => (parsedGrossWeight ?? 0) > 0;

  bool get canConfirmGateIn =>
      isTareWeightValid &&
      isGrossWeightValid &&
      progress == GateInProgress.ready &&
      !isLoading;

  GateInState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    GateInPage? page,
    String? searchQuery,
    int? searchClearToken,
    GateInWeightField? selectedWeightField,
    GateInWeightSource? weightSource,
    String? tareWeightDraft,
    String? grossWeightDraft,
    String? savedTareWeight,
    String? savedTareCapturedAt,
    String? savedGrossWeight,
    String? savedGrossCapturedAt,
    String? reason,
    String? savedReason,
    String? savedGrossReason,
    bool? weighbridgeReadingsRefreshed,
    bool? isConfirmationVisible,
    GateInProgress? progress,
    bool? manualFallbackAuthorized,
  }) {
    return GateInState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      searchClearToken: searchClearToken ?? this.searchClearToken,
      selectedWeightField: selectedWeightField ?? this.selectedWeightField,
      weightSource: weightSource ?? this.weightSource,
      tareWeightDraft: tareWeightDraft ?? this.tareWeightDraft,
      grossWeightDraft: grossWeightDraft ?? this.grossWeightDraft,
      savedTareWeight: savedTareWeight ?? this.savedTareWeight,
      savedTareCapturedAt: savedTareCapturedAt ?? this.savedTareCapturedAt,
      savedGrossWeight: savedGrossWeight ?? this.savedGrossWeight,
      savedGrossCapturedAt: savedGrossCapturedAt ?? this.savedGrossCapturedAt,
      reason: reason ?? this.reason,
      savedReason: savedReason ?? this.savedReason,
      savedGrossReason: savedGrossReason ?? this.savedGrossReason,
      weighbridgeReadingsRefreshed:
          weighbridgeReadingsRefreshed ?? this.weighbridgeReadingsRefreshed,
      isConfirmationVisible:
          isConfirmationVisible ?? this.isConfirmationVisible,
      progress: progress ?? this.progress,
      manualFallbackAuthorized:
          manualFallbackAuthorized ?? this.manualFallbackAuthorized,
    );
  }
}
