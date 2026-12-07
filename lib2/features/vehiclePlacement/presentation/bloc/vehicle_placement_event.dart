import 'package:equatable/equatable.dart';

class VehiclePlacementEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum VehiclePlacementAction {
  openFilters,
  selectFilter,
  applyFilters,
  submitPlacement,
  backToOverview,
  refreshStatus,
}

class VehiclePlacementActionEvent extends VehiclePlacementEvent {
  VehiclePlacementActionEvent(this.action, {this.filterName, this.filterValue});

  final VehiclePlacementAction action;
  final String? filterName;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterName, ?filterValue];
}
