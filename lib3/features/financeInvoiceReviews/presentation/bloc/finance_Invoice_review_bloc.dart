import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_invoice_review_event.dart';
import 'package:volt/features/financeInvoiceReviews/presentation/bloc/finance_invoice_review_state.dart';
import 'package:volt/features/financeInvoiceReviews/repository/finance_invoice_review_repo.dart';

class FinanceInvoiceReviewBloc
    extends Bloc<FinanceInvoiceReviewEvent, FinanceInvoiceReviewState> {
  FinanceInvoiceReviewBloc({required this.repository})
    : super(const FinanceInvoiceReviewState()) {
    on<FinanceInvoiceReviewActionEvent>(_onAction);
  }

  final FinanceInvoiceReviewRepo repository;

  void _onAction(
    FinanceInvoiceReviewActionEvent event,
    Emitter<FinanceInvoiceReviewState> emit,
  ) {
    switch (event.action) {
      case FinanceInvoiceReviewAction.selectInvoice:
        final index = event.invoiceIndex;
        if (index != null && index >= 0) {
          emit(state.copyWith(selectedIndex: index));
        }
      case FinanceInvoiceReviewAction.openInvoice:
        emit(state.copyWith(showDetail: true, clearDecision: true));
      case FinanceInvoiceReviewAction.backToList:
        emit(state.copyWith(showDetail: false, clearDecision: true));
      case FinanceInvoiceReviewAction.approveInvoice:
        emit(state.copyWith(decision: 'Approved'));
      case FinanceInvoiceReviewAction.rejectInvoice:
        emit(state.copyWith(decision: 'Rejected'));
      case FinanceInvoiceReviewAction.refreshStatus:
        emit(state.copyWith(clearDecision: true));
    }
  }
}
