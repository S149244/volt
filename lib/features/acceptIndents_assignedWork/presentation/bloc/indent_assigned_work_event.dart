import 'package:equatable/equatable.dart';

class IndentAssignedWorkEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum IndentAssignedWorkAction {
  openFilters,
  selectFilter,
  applyFilters,
  backToOverview,
  refreshStatus,
}

class IndentAssignedWorkActionEvent extends IndentAssignedWorkEvent {
  IndentAssignedWorkActionEvent(this.action, {this.filterName, this.filterValue});

  final IndentAssignedWorkAction action;
  final String? filterName;
  final String? filterValue;

  @override
  List<Object> get props => [action, ?filterName, ?filterValue];
}
