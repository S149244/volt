class IndentAssignedWorkState {
  const IndentAssignedWorkState({
    this.isLoading = false,
    this.message,
    this.showFilters = false,
    this.sourceAggregatesLoading = false,
    this.filtersApplied = false,
    this.plant,
    this.transporter,
    this.shipment,
    this.date,
  });

  final bool isLoading;
  final String? message;
  final bool showFilters;
  final bool sourceAggregatesLoading;
  final bool filtersApplied;
  final String? plant;
  final String? transporter;
  final String? shipment;
  final String? date;

  IndentAssignedWorkState copyWith({
    bool? isLoading,
    String? message,
    bool? showFilters,
    bool? sourceAggregatesLoading,
    bool? filtersApplied,
    String? plant,
    String? transporter,
    String? shipment,
    String? date,
    bool clearFilters = false,
  }) {
    return IndentAssignedWorkState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      showFilters: showFilters ?? this.showFilters,
      sourceAggregatesLoading:
          sourceAggregatesLoading ?? this.sourceAggregatesLoading,
      filtersApplied: filtersApplied ?? this.filtersApplied,
      plant: clearFilters ? null : plant ?? this.plant,
      transporter: clearFilters ? null : transporter ?? this.transporter,
      shipment: clearFilters ? null : shipment ?? this.shipment,
      date: clearFilters ? null : date ?? this.date,
    );
  }
}
