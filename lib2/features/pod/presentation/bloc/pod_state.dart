class PODState {
  final bool isLoading;
  final String? message;
  final bool showRelatedStatus;
  final bool hasPod;

  const PODState({
    this.isLoading = false,
    this.message,
    this.showRelatedStatus = false,
    this.hasPod = true,
  });

  PODState copyWith({
    bool? isLoading,
    String? message,
    bool? showRelatedStatus,
    bool? hasPod,
    bool clearMessage = false,
  }) {
    return PODState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showRelatedStatus: showRelatedStatus ?? this.showRelatedStatus,
      hasPod: hasPod ?? this.hasPod,
    );
  }
}
