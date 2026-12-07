enum GateOutPage { taskList, grossDhanCheck, weightCapture, readiness }

enum GateOutWeightField { tare, gross }

enum GateOutValidationStatus {
  notCalculated,
  awaitingValidation,
  match,
  mismatch,
  failed,
}

class GateOutState {
  const GateOutState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.message,
    this.page = GateOutPage.taskList,
    this.searchQuery = '',
    this.searchClearToken = 0,
    this.selectedWeightField = GateOutWeightField.tare,
    this.weightDraft = '8420',
    this.weightReason = '',
    this.tareWeight = '8420',
    this.tareCapturedAt = '13 Nov 2026, 08:42 IST',
    this.grossWeight = '10580',
    this.grossCapturedAt = '13 Nov 2026, 11:10 IST',
    this.tareReason = '',
    this.grossReason = '',
    this.weighbridgeReadingsRefreshed = true,
    this.physicalQuantityDraft = const {
      'L1': '10',
      'L2': '20',
      'B1': '1',
      'B2': '20',
      'Misc': '5',
      'H1': '0',
      'H2': '0',
    },
    this.dhanCheckConfigured = true,
    this.grossReadingAvailable = true,
    this.validationStatus = GateOutValidationStatus.notCalculated,
    this.authorizationStatusVisible = false,
    this.mismatchDialogVisible = false,
    this.manualCaptureAuthorized = true,
  });

  final bool isLoading;
  final bool isSubmitting;
  final String? message;
  final GateOutPage page;
  final String searchQuery;
  final int searchClearToken;
  final GateOutWeightField selectedWeightField;
  final String weightDraft;
  final String weightReason;
  final String tareWeight;
  final String tareCapturedAt;
  final String grossWeight;
  final String grossCapturedAt;
  final String tareReason;
  final String grossReason;
  final bool weighbridgeReadingsRefreshed;
  final Map<String, String> physicalQuantityDraft;
  final bool dhanCheckConfigured;
  final bool grossReadingAvailable;
  final GateOutValidationStatus validationStatus;
  final bool authorizationStatusVisible;
  final bool mismatchDialogVisible;
  final bool manualCaptureAuthorized;

  int? get totalPhysicalCases {
    var total = 0;
    for (final value in physicalQuantityDraft.values) {
      final quantity = int.tryParse(value.trim());
      if (quantity == null || quantity < 0) return null;
      total += quantity;
    }
    return total;
  }

  bool get hasInvalidQuantity => totalPhysicalCases == null;

  bool get quantityFieldsReadOnly => !dhanCheckConfigured || isSubmitting;

  String get selectedSavedWeight =>
      selectedWeightField == GateOutWeightField.tare ? tareWeight : grossWeight;

  bool get isWeightDraftValid {
    final parsed = int.tryParse(weightDraft.replaceAll(',', '').trim());
    return parsed != null && parsed > 0;
  }

  bool get canSaveManualWeight =>
      manualCaptureAuthorized &&
      isWeightDraftValid &&
      weightReason.trim().isNotEmpty &&
      !isLoading;

  bool get canCalculate =>
      dhanCheckConfigured &&
      grossReadingAvailable &&
      totalPhysicalCases != null &&
      !isSubmitting &&
      !isLoading;

  GateOutState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? message,
    bool clearMessage = false,
    GateOutPage? page,
    String? searchQuery,
    int? searchClearToken,
    GateOutWeightField? selectedWeightField,
    String? weightDraft,
    String? weightReason,
    String? tareWeight,
    String? tareCapturedAt,
    String? grossWeight,
    String? grossCapturedAt,
    String? tareReason,
    String? grossReason,
    bool? weighbridgeReadingsRefreshed,
    Map<String, String>? physicalQuantityDraft,
    bool? dhanCheckConfigured,
    bool? grossReadingAvailable,
    GateOutValidationStatus? validationStatus,
    bool? authorizationStatusVisible,
    bool? mismatchDialogVisible,
    bool? manualCaptureAuthorized,
  }) {
    return GateOutState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      searchClearToken: searchClearToken ?? this.searchClearToken,
      selectedWeightField: selectedWeightField ?? this.selectedWeightField,
      weightDraft: weightDraft ?? this.weightDraft,
      weightReason: weightReason ?? this.weightReason,
      tareWeight: tareWeight ?? this.tareWeight,
      tareCapturedAt: tareCapturedAt ?? this.tareCapturedAt,
      grossWeight: grossWeight ?? this.grossWeight,
      grossCapturedAt: grossCapturedAt ?? this.grossCapturedAt,
      tareReason: tareReason ?? this.tareReason,
      grossReason: grossReason ?? this.grossReason,
      weighbridgeReadingsRefreshed:
          weighbridgeReadingsRefreshed ?? this.weighbridgeReadingsRefreshed,
      physicalQuantityDraft:
          physicalQuantityDraft ?? this.physicalQuantityDraft,
      dhanCheckConfigured: dhanCheckConfigured ?? this.dhanCheckConfigured,
      grossReadingAvailable:
          grossReadingAvailable ?? this.grossReadingAvailable,
      validationStatus: validationStatus ?? this.validationStatus,
      authorizationStatusVisible:
          authorizationStatusVisible ?? this.authorizationStatusVisible,
      mismatchDialogVisible:
          mismatchDialogVisible ?? this.mismatchDialogVisible,
      manualCaptureAuthorized:
          manualCaptureAuthorized ?? this.manualCaptureAuthorized,
    );
  }
}
