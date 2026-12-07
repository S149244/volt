class VehiclePlacementState {
  const VehiclePlacementState({
    this.isLoading = false,
    this.message,
    this.showFilters = false,
    this.placementAcknowledged = false,
    this.transporter,
    this.date,
  });

  final bool isLoading;
  final String? message;
  final bool showFilters;
  final bool placementAcknowledged;
  final String? transporter;
  final String? date;

  VehiclePlacementState copyWith({
    bool? isLoading,
    String? message,
    bool? showFilters,
    bool? placementAcknowledged,
    String? transporter,
    String? date,
  }) {
    return VehiclePlacementState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      showFilters: showFilters ?? this.showFilters,
      placementAcknowledged:
          placementAcknowledged ?? this.placementAcknowledged,
      transporter: transporter ?? this.transporter,
      date: date ?? this.date,
    );
  }
}
