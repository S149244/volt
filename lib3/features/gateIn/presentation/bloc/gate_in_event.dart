import 'package:equatable/equatable.dart';

class GateInEvent extends Equatable {
  const GateInEvent();

  @override
  List<Object> get props => [];
}

enum GateInAction {
  searchShipments,
  clearSearch,
  openRecord,
  openWeightCapture,
  selectWeightField,
  returnToTaskList,
  updateTareWeight,
  updateGrossWeight,
  updateReason,
  addFortyKg,
  selectReason,
  saveWeight,
  cancelWeightEdit,
  enableManualFallback,
  weighbridgeReadingUnavailable,
  confirmGateIn,
  cancelConfirmation,
  submitGateIn,
  refreshTasks,
  refreshStatus,
  refreshWeighbridgeReadings,
  returnToGateHome,
}

class GateInActionEvent extends GateInEvent {
  const GateInActionEvent(this.action, {this.value});

  final GateInAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
