class PendingPodState {
  final bool isLoading;
  final String? message;
  final bool showRelatedStatus;
  final bool hasPod;

  const PendingPodState({
    this.isLoading = false,
    this.message,
    this.showRelatedStatus = false,
    this.hasPod = true,
  });

  PendingPodState copyWith({
    bool? isLoading,
    String? message,
    bool? showRelatedStatus,
    bool? hasPod,
    bool clearMessage = false,
  }) {
    return PendingPodState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showRelatedStatus: showRelatedStatus ?? this.showRelatedStatus,
      hasPod: hasPod ?? this.hasPod,
    );
  }
}
