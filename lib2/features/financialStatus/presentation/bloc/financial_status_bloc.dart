import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_event.dart';
import 'package:volt/features/financialStatus/presentation/bloc/financial_status_state.dart';
import 'package:volt/features/financialStatus/repository/financial_status_repo.dart';

class FinancialStatusBloc
    extends Bloc<FinancialStatusEvent, FinancialStatusState> {
  FinancialStatusBloc({required this.repository})
    : super(const FinancialStatusState()) {
    on<FinancialStatusActionEvent>(_onAction);
  }

  final FinancialStatusRepo repository;

  Future<void> _onAction(
    FinancialStatusActionEvent event,
    Emitter<FinancialStatusState> emit,
  ) async {
    switch (event.action) {
      case FinancialStatusAction.openFilters:
        emit(state.copyWith(showFilters: true));
      case FinancialStatusAction.selectFilter:
        final name = event.filterName;
        final value = event.filterValue;
        if (name == null || value == null) return;
        emit(
          state.copyWith(
            plant: name == 'Plant' ? value : null,
            transporter: name == 'Transporter' ? value : null,
            shipment: name == 'Shipment' ? value : null,
            date: name == 'Date' ? value : null,
            clearFilters: false,
          ),
        );
      case FinancialStatusAction.applyFilters:
        emit(state.copyWith(showFilters: false, filtersApplied: true));
      case FinancialStatusAction.backToOverview:
        emit(state.copyWith(showFilters: false, clearFilters: true));
      case FinancialStatusAction.refreshStatus:
        emit(state.copyWith(sourceAggregatesLoading: true));
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (!emit.isDone) {
          emit(state.copyWith(sourceAggregatesLoading: false));
        }
    }
  }
}
