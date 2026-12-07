class LiveTrackingState {
  const LiveTrackingState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.lastUpdated = '13 Nov, 13:05 IST',
    this.nextUpdate = '13:30 IST',
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final String lastUpdated;
  final String nextUpdate;

  LiveTrackingState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    String? lastUpdated,
    String? nextUpdate,
  }) {
    return LiveTrackingState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      nextUpdate: nextUpdate ?? this.nextUpdate,
    );
  }
}
