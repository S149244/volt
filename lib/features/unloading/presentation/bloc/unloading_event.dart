import 'package:equatable/equatable.dart';

class UnloadingEvent extends Equatable {
  const UnloadingEvent();

  @override
  List<Object?> get props => [];
}

enum UnloadingAction {
  openReview,
  updateRemarks,
  refreshDecision,
  acceptUnloading,
  rejectUnloading,
  backToActivity,
}

class UnloadingActionEvent extends UnloadingEvent {
  const UnloadingActionEvent(this.action, {this.shipmentId, this.remarks});

  final UnloadingAction action;
  final String? shipmentId;
  final String? remarks;

  @override
  List<Object?> get props => [action, shipmentId, remarks];
}
