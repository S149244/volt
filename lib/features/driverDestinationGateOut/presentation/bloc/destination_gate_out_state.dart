class DestinationGateOutState {
  const DestinationGateOutState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.pin = '',
    this.gateOutAcknowledged = false,
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final String pin;
  final bool gateOutAcknowledged;

  DestinationGateOutState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    String? pin,
    bool? gateOutAcknowledged,
  }) {
    return DestinationGateOutState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      pin: pin ?? this.pin,
      gateOutAcknowledged: gateOutAcknowledged ?? this.gateOutAcknowledged,
    );
  }
}
