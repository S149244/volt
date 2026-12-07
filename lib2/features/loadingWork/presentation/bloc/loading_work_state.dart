enum LoadingWorkPage {
  record,
  materials,
  materialReview,
  editMaterial,
  worklist,
  completionReview,
}

enum LoadingStartStatus { notStarted, submitting, pending, acknowledged }

enum LoadingLineDecision { draft, pending, accepted, rejected }

enum LoadingCompletionStatus {
  ready,
  submitting,
  pending,
  acknowledged,
  rejected,
}

class LoadingWorkState {
  const LoadingWorkState({
    this.isLoading = false,
    this.message,
    this.page = LoadingWorkPage.record,
    this.isStartConfirmationVisible = false,
    this.loadingStartStatus = LoadingStartStatus.notStarted,
    this.lineDecision = LoadingLineDecision.draft,
    this.completionStatus = LoadingCompletionStatus.ready,
    this.shipmentId = 'SHP-100245',
    this.truckNumber = 'HR 55 AB 1234',
    this.driverName = 'Rakesh Kumar',
    this.origin = 'Greater Noida',
    this.destination = 'Jaipur Hub',
    this.dockNumber = 'DOCK-06',
    this.checkerName = 'Kavita Singh',
    this.arrivalTime = '09:10 IST',
    this.materialCode = 'PEP750',
    this.materialName = 'Pepsi PET 750 ml',
    this.batchNumber = 'PEP131126-A',
    this.plannedCases = 120,
    this.actualQuantityDraft = '120',
    this.varianceReason = '',
  });

  final bool isLoading;
  final String? message;
  final LoadingWorkPage page;
  final bool isStartConfirmationVisible;
  final LoadingStartStatus loadingStartStatus;
  final LoadingLineDecision lineDecision;
  final LoadingCompletionStatus completionStatus;
  final String shipmentId;
  final String truckNumber;
  final String driverName;
  final String origin;
  final String destination;
  final String dockNumber;
  final String checkerName;
  final String arrivalTime;
  final String materialCode;
  final String materialName;
  final String batchNumber;
  final int plannedCases;
  final String actualQuantityDraft;
  final String varianceReason;

  int? get actualCases =>
      int.tryParse(actualQuantityDraft.replaceAll(',', '').trim());

  bool get actualQuantityValid => (actualCases ?? -1) >= 0;

  bool get hasVariance => actualQuantityValid && actualCases != plannedCases;

  bool get canSaveLine =>
      actualQuantityValid &&
      (!hasVariance || varianceReason.trim().isNotEmpty) &&
      !isLoading;

  bool get canCompleteLoading =>
      loadingStartStatus == LoadingStartStatus.acknowledged &&
      lineDecision == LoadingLineDecision.accepted &&
      (completionStatus == LoadingCompletionStatus.ready ||
          completionStatus == LoadingCompletionStatus.rejected);

  bool get shouldShowMaterialLine =>
      loadingStartStatus != LoadingStartStatus.notStarted ||
      lineDecision != LoadingLineDecision.draft;

  LoadingWorkState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    LoadingWorkPage? page,
    bool? isStartConfirmationVisible,
    LoadingStartStatus? loadingStartStatus,
    LoadingLineDecision? lineDecision,
    LoadingCompletionStatus? completionStatus,
    String? shipmentId,
    String? truckNumber,
    String? driverName,
    String? origin,
    String? destination,
    String? dockNumber,
    String? checkerName,
    String? arrivalTime,
    String? materialCode,
    String? materialName,
    String? batchNumber,
    int? plannedCases,
    String? actualQuantityDraft,
    String? varianceReason,
  }) {
    return LoadingWorkState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      isStartConfirmationVisible:
          isStartConfirmationVisible ?? this.isStartConfirmationVisible,
      loadingStartStatus: loadingStartStatus ?? this.loadingStartStatus,
      lineDecision: lineDecision ?? this.lineDecision,
      completionStatus: completionStatus ?? this.completionStatus,
      shipmentId: shipmentId ?? this.shipmentId,
      truckNumber: truckNumber ?? this.truckNumber,
      driverName: driverName ?? this.driverName,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      dockNumber: dockNumber ?? this.dockNumber,
      checkerName: checkerName ?? this.checkerName,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      materialCode: materialCode ?? this.materialCode,
      materialName: materialName ?? this.materialName,
      batchNumber: batchNumber ?? this.batchNumber,
      plannedCases: plannedCases ?? this.plannedCases,
      actualQuantityDraft: actualQuantityDraft ?? this.actualQuantityDraft,
      varianceReason: varianceReason ?? this.varianceReason,
    );
  }
}
