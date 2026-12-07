import 'package:equatable/equatable.dart';

class FinanceInvoiceReviewEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum FinanceInvoiceReviewAction {
  selectInvoice,
  openInvoice,
  backToList,
  approveInvoice,
  rejectInvoice,
  refreshStatus,
}

class FinanceInvoiceReviewActionEvent extends FinanceInvoiceReviewEvent {
  FinanceInvoiceReviewActionEvent(this.action, {this.invoiceIndex});

  final FinanceInvoiceReviewAction action;
  final int? invoiceIndex;

  @override
  List<Object> get props => [action, ?invoiceIndex];
}
