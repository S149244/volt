class DriverVlsiStartTripState {
  const DriverVlsiStartTripState({
    this.isLoading = false,
    this.message,
    this.showSearch = false,
    this.query = '',
    this.hasMatches = true,
    this.odometer = '84,215',
    this.photoAttached = true,
    this.startAcknowledged = false,
  });

  final bool isLoading;
  final String? message;
  final bool showSearch;
  final String query;
  final bool hasMatches;
  final String odometer;
  final bool photoAttached;
  final bool startAcknowledged;

  DriverVlsiStartTripState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showSearch,
    String? query,
    bool? hasMatches,
    String? odometer,
    bool? photoAttached,
    bool? startAcknowledged,
  }) {
    return DriverVlsiStartTripState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showSearch: showSearch ?? this.showSearch,
      query: query ?? this.query,
      hasMatches: hasMatches ?? this.hasMatches,
      odometer: odometer ?? this.odometer,
      photoAttached: photoAttached ?? this.photoAttached,
      startAcknowledged: startAcknowledged ?? this.startAcknowledged,
    );
  }
}
