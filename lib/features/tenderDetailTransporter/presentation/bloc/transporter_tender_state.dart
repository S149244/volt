class TransporterTenderState {
  const TransporterTenderState({
    this.isLoading = false,
    this.message,
    this.decision,
    this.responseReceived = false,
  });

  final bool isLoading;
  final String? message;
  final String? decision;
  final bool responseReceived;

  TransporterTenderState copyWith({
    bool? isLoading,
    String? message,
    String? decision,
    bool? responseReceived,
    bool clearDecision = false,
    bool clearMessage = false,
  }) {
    return TransporterTenderState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      decision: clearDecision ? null : decision ?? this.decision,
      responseReceived: responseReceived ?? this.responseReceived,
    );
  }
}
