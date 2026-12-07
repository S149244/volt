class TenderIntentState {
  const TenderIntentState({
    this.isLoading = false,
    this.message,
    this.decision,
    this.responseReceived = false,
  });

  final bool isLoading;
  final String? message;
  final String? decision;
  final bool responseReceived;

  TenderIntentState copyWith({
    bool? isLoading,
    String? message,
    String? decision,
    bool? responseReceived,
    bool clearDecision = false,
    bool clearMessage = false,
  }) {
    return TenderIntentState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      decision: clearDecision ? null : decision ?? this.decision,
      responseReceived: responseReceived ?? this.responseReceived,
    );
  }
}
