class FreightInvoicesState {
  const FreightInvoicesState({
    this.isLoading = false,
    this.message,
    this.showFilters = false,
    this.placementAcknowledged = false,
    this.currentScreen = 'list',
    this.selectedInvoiceId,
    this.shipmentNumber,
    this.invoiceNumber,
    this.amount,
    this.date,
  });

  final bool isLoading;
  final String? message;
  final bool showFilters;
  final bool placementAcknowledged;
  final String currentScreen;
  final String? selectedInvoiceId;
  final String? shipmentNumber;
  final String? invoiceNumber;
  final String? amount;
  final String? date;

  FreightInvoicesState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? showFilters,
    bool? placementAcknowledged,
    String? currentScreen,
    String? selectedInvoiceId,
    String? shipmentNumber,
    String? invoiceNumber,
    String? amount,
    String? date,
  }) {
    return FreightInvoicesState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      showFilters: showFilters ?? this.showFilters,
      placementAcknowledged:
          placementAcknowledged ?? this.placementAcknowledged,
      currentScreen: currentScreen ?? this.currentScreen,
      selectedInvoiceId: selectedInvoiceId ?? this.selectedInvoiceId,
      shipmentNumber: shipmentNumber ?? this.shipmentNumber,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}
