class FinanceInvoiceReviewState {
  final bool isLoading;
  final String? message;
  final int selectedIndex;
  final bool showDetail;
  final String? decision;

  const FinanceInvoiceReviewState({
    this.isLoading = false,
    this.message,
    this.selectedIndex = 0,
    this.showDetail = false,
    this.decision,
  });

  FinanceInvoiceReviewState copyWith({
    bool? isLoading,
    String? message,
    int? selectedIndex,
    bool? showDetail,
    String? decision,
    bool clearDecision = false,
  }) {
    return FinanceInvoiceReviewState(
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      showDetail: showDetail ?? this.showDetail,
      decision: clearDecision ? null : decision ?? this.decision,
    );
  }

}
