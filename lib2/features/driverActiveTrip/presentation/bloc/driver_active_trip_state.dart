class DriverActiveTripState {
  const DriverActiveTripState({
    this.message,
    this.showSearch = false,
    this.query = '',
    this.showStops = false,
    this.showPodStatus = false,
    this.showDocuments = false,
  });

  final String? message;
  final bool showSearch;
  final String query;
  final bool showStops;
  final bool showPodStatus;
  final bool showDocuments;

  DriverActiveTripState copyWith({
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    bool? showStops,
    bool? showPodStatus,
    bool? showDocuments,
  }) {
    return DriverActiveTripState(
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      showStops: showStops ?? this.showStops,
      showPodStatus: showPodStatus ?? this.showPodStatus,
      showDocuments: showDocuments ?? this.showDocuments,
    );
  }
}
