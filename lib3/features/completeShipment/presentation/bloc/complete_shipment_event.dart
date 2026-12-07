import 'package:equatable/equatable.dart';

class CompleteShipmentEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum CompleteShipmentAction {
  openFilters,
  selectFilter,
  applyFilters,
  openShipment,
  refreshHistory,
  backToOverview,
}

class CompleteShipmentActionEvent extends CompleteShipmentEvent {
  CompleteShipmentActionEvent(this.action, {this.filterValue});

  final CompleteShipmentAction action;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterValue];
}
