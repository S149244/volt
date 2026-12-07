class DriverTripSummaryState {
  const DriverTripSummaryState({
    this.showSearch = false,
    this.query = '',
    this.hasMatches = true,
    this.message,
  });

  final bool showSearch;
  final String query;
  final bool hasMatches;
  final String? message;

  DriverTripSummaryState copyWith({
    bool? showSearch,
    String? query,
    bool? hasMatches,
    String? message,
    bool clearMessage = false,
  }) {
    return DriverTripSummaryState(
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      hasMatches: hasMatches ?? this.hasMatches,
      message: clearMessage ? null : message ?? this.message,
    );
  }
}
