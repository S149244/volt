class DestinationGateInState {
  const DestinationGateInState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.pin = '',
    this.gateInAcknowledged = false,
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final String pin;
  final bool gateInAcknowledged;

  DestinationGateInState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    String? pin,
    bool? gateInAcknowledged,
  }) {
    return DestinationGateInState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      pin: pin ?? this.pin,
      gateInAcknowledged: gateInAcknowledged ?? this.gateInAcknowledged,
    );
  }
}
