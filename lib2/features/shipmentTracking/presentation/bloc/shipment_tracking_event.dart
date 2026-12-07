import 'package:equatable/equatable.dart';

class ShipmentTrackingEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum ShipmentTrackingAction {
  selectRecord,
  openShipment,
  openTracking,
  togglePodStatus,
  toggleRelatedDocuments,
  backToList,
  backToWork,
}

class ShipmentTrackingActionEvent extends ShipmentTrackingEvent {
  ShipmentTrackingActionEvent(this.action, {this.recordIndex});

  final ShipmentTrackingAction action;
  final int? recordIndex;

  @override
  List<Object> get props => [action, ?recordIndex];
}
