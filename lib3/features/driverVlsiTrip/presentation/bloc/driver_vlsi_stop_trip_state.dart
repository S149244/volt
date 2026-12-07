class DriverVlsiStopTripState {
  const DriverVlsiStopTripState({
    this.showSearch = false,
    this.query = '',
    this.hasMatches = true,
    this.firstDropGateInComplete = false,
    this.finalStopStarted = false,
    this.finalStopComplete = false,
    this.isLoading = false,
    this.finalOdometer = '84,548',
    this.finalOdometerPhotoCaptured = false,
    this.message,
  });

  final bool showSearch;
  final String query;
  final bool hasMatches;
  final bool firstDropGateInComplete;
  final bool finalStopStarted;
  final bool finalStopComplete;
  final bool isLoading;
  final String finalOdometer;
  final bool finalOdometerPhotoCaptured;
  final String? message;

  DriverVlsiStopTripState copyWith({
    bool? showSearch,
    String? query,
    bool? hasMatches,
    bool? firstDropGateInComplete,
    bool? finalStopStarted,
    bool? finalStopComplete,
    bool? isLoading,
    String? finalOdometer,
    bool? finalOdometerPhotoCaptured,
    String? message,
    bool clearMessage = false,
  }) {
    return DriverVlsiStopTripState(
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      hasMatches: hasMatches ?? this.hasMatches,
      firstDropGateInComplete:
          firstDropGateInComplete ?? this.firstDropGateInComplete,
      finalStopStarted: finalStopStarted ?? this.finalStopStarted,
      finalStopComplete: finalStopComplete ?? this.finalStopComplete,
      isLoading: isLoading ?? this.isLoading,
      finalOdometer: finalOdometer ?? this.finalOdometer,
      finalOdometerPhotoCaptured:
          finalOdometerPhotoCaptured ?? this.finalOdometerPhotoCaptured,
      message: clearMessage ? null : message ?? this.message,
    );
  }
}
