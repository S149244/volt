enum ShippingStoreConfirmationStatus {
  ready,
  missingMandatoryDocument,
  receivedByMiddleware,
  acknowledged,
  failed,
  confirmed,
}

class ShippingStoreState {
  const ShippingStoreState({
    this.isLoading = false,
    this.message,
    this.receiptChecked = true,
    this.status = ShippingStoreConfirmationStatus.ready,
  });

  final bool isLoading;
  final String? message;
  final bool receiptChecked;
  final ShippingStoreConfirmationStatus status;

  ShippingStoreState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    bool? receiptChecked,
    ShippingStoreConfirmationStatus? status,
  }) {
    return ShippingStoreState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      receiptChecked: receiptChecked ?? this.receiptChecked,
      status: status ?? this.status,
    );
  }
}
