import 'package:equatable/equatable.dart';

class FreightInvoicesEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum FreightInvoicesAction {
  openFilters,
  selectFilter,
  applyFilters,
  submitPlacement,
  backToOverview,
  refreshStatus,
}

class FreightInvoicesActionEvent extends FreightInvoicesEvent {
  FreightInvoicesActionEvent(this.action, {this.filterName, this.filterValue});

  final FreightInvoicesAction action;
  final String? filterName;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterName, ?filterValue];
}
