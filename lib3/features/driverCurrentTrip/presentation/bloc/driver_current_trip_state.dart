class DriverCurrentTripState {
  const DriverCurrentTripState({
    this.message,
    this.showSearch = false,
    this.query = '',
  });

  final String? message;
  final bool showSearch;
  final String query;

  DriverCurrentTripState copyWith({
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
  }) {
    return DriverCurrentTripState(
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
    );
  }
}
