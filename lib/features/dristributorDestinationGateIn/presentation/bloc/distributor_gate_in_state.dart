class DistributorGateInState {
  const DistributorGateInState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.gateInPinVisible = false,
    this.gateOutPinVisible = false,
    this.gateInPin = '482916',
    this.gateOutPin = '735284',
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final bool gateInPinVisible;
  final bool gateOutPinVisible;
  final String gateInPin;
  final String gateOutPin;

  DistributorGateInState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    bool? gateInPinVisible,
    bool? gateOutPinVisible,
  }) {
    return DistributorGateInState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      gateInPinVisible: gateInPinVisible ?? this.gateInPinVisible,
      gateOutPinVisible: gateOutPinVisible ?? this.gateOutPinVisible,
      gateInPin: gateInPin,
      gateOutPin: gateOutPin,
    );
  }
}
