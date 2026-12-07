class CompleteShipmentState {
  const CompleteShipmentState({
    this.isLoading = false,
    this.message,
    this.showFilters = false,
    this.showDetails = false,
    this.searchQuery = '',
  });

  final bool isLoading;
  final String? message;
  final bool showFilters;
  final bool showDetails;
  final String searchQuery;

  CompleteShipmentState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showFilters,
    bool? showDetails,
    String? searchQuery,
  }) {
    return CompleteShipmentState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showFilters: showFilters ?? this.showFilters,
      showDetails: showDetails ?? this.showDetails,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
