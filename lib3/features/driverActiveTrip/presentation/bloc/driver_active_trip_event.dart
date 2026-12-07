import 'package:equatable/equatable.dart';

class DriverActiveTripEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DriverActiveTripAction {
  toggleSearch,
  search,
  openStops,
  submitPod,
  togglePodStatus,
  toggleDocuments,
  openDestinationGateIn,
  openDestinationGateOut,
  trackShipment,
  reportIssue,
}

class DriverActiveTripActionEvent extends DriverActiveTripEvent {
  DriverActiveTripActionEvent(this.action, {this.query});

  final DriverActiveTripAction action;
  final String? query;

  @override
  List<Object> get props => [action, ?query];
}
