import 'package:equatable/equatable.dart';

class FinancialStatusEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum FinancialStatusAction {
  openFilters,
  selectFilter,
  applyFilters,
  backToOverview,
  refreshStatus,
}

class FinancialStatusActionEvent extends FinancialStatusEvent {
  FinancialStatusActionEvent(this.action, {this.filterName, this.filterValue});

  final FinancialStatusAction action;
  final String? filterName;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterName, ?filterValue];
}
