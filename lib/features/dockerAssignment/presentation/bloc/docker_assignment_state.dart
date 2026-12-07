enum DockerAssignmentPage { assignment, overrideConfirmation, dockInspection }

enum DockerArrivalProgress {
  ready,
  submitting,
  assignmentPending,
  arrivalPending,
  acknowledged,
}

class DockerAssignmentState {
  const DockerAssignmentState({
    this.isLoading = false,
    this.message,
    this.page = DockerAssignmentPage.assignment,
    this.sourceGateInAcknowledged = true,
    this.dockAssignmentAvailable = true,
    this.originalDockNumber = 'DOCK-04',
    this.finalDockNumber = 'DOCK-06',
    this.overrideReason = '',
    this.progress = DockerArrivalProgress.ready,
    this.isEditingFinalDock = false,
    this.finalDockBeforeEdit,
    this.finalDockInputRevision = 0,
  });

  final bool isLoading;
  final String? message;
  final DockerAssignmentPage page;
  final bool sourceGateInAcknowledged;
  final bool dockAssignmentAvailable;
  final String originalDockNumber;
  final String finalDockNumber;
  final String overrideReason;
  final DockerArrivalProgress progress;
  final bool isEditingFinalDock;
  final String? finalDockBeforeEdit;
  final int finalDockInputRevision;

  bool get requiresOverride =>
      dockAssignmentAvailable &&
      finalDockNumber.trim().isNotEmpty &&
      finalDockNumber.trim().toUpperCase() !=
          originalDockNumber.trim().toUpperCase();

  bool get canRecordDockArrival =>
      sourceGateInAcknowledged &&
      finalDockNumber.trim().isNotEmpty &&
      progress == DockerArrivalProgress.ready;

  bool get canConfirmOverride =>
      canRecordDockArrival &&
      requiresOverride &&
      overrideReason.trim().isNotEmpty;

  bool get finalDockReadOnly => progress != DockerArrivalProgress.ready;

  DockerAssignmentState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    DockerAssignmentPage? page,
    bool? sourceGateInAcknowledged,
    bool? dockAssignmentAvailable,
    String? originalDockNumber,
    String? finalDockNumber,
    String? overrideReason,
    DockerArrivalProgress? progress,
    bool? isEditingFinalDock,
    String? finalDockBeforeEdit,
    bool clearFinalDockBeforeEdit = false,
    int? finalDockInputRevision,
  }) {
    return DockerAssignmentState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      page: page ?? this.page,
      sourceGateInAcknowledged:
          sourceGateInAcknowledged ?? this.sourceGateInAcknowledged,
      dockAssignmentAvailable:
          dockAssignmentAvailable ?? this.dockAssignmentAvailable,
      originalDockNumber: originalDockNumber ?? this.originalDockNumber,
      finalDockNumber: finalDockNumber ?? this.finalDockNumber,
      overrideReason: overrideReason ?? this.overrideReason,
      progress: progress ?? this.progress,
      isEditingFinalDock: isEditingFinalDock ?? this.isEditingFinalDock,
      finalDockBeforeEdit: clearFinalDockBeforeEdit
          ? null
          : finalDockBeforeEdit ?? this.finalDockBeforeEdit,
      finalDockInputRevision:
          finalDockInputRevision ?? this.finalDockInputRevision,
    );
  }
}
