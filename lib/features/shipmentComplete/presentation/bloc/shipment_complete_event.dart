import 'package:equatable/equatable.dart';

class ShipmentCompleteEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum ShipmentCompleteAction {
  selectRecord,
  openShipment,
  openTracking,
  togglePodStatus,
  toggleRelatedDocuments,
  refreshHistory,
  backToList,
  backToWork,
}

class ShipmentCompleteActionEvent extends ShipmentCompleteEvent {
  ShipmentCompleteActionEvent(this.action, {this.recordIndex});

  final ShipmentCompleteAction action;
  final int? recordIndex;

  @override
  List<Object> get props => [action, ?recordIndex];
}
