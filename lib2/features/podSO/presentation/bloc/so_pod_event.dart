import 'package:equatable/equatable.dart';

class SoPodEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum SoPodAction {
  openFilters,
  selectFilter,
  applyFilters,
  backToOverview,
  refreshStatus,
}

class SoPodActionEvent extends SoPodEvent {
  SoPodActionEvent(this.action, {this.filterName, this.filterValue});

  final SoPodAction action;
  final String? filterName;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterName, ?filterValue];
}
