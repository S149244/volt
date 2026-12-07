import 'package:equatable/equatable.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';

class GateOutEvent extends Equatable {
  const GateOutEvent();

  @override
  List<Object?> get props => [];
}

enum GateOutAction {
  searchShipments,
  clearSearch,
  openCheck,
  backToTaskList,
  updateQuantity,
  calculateQuantity,
  openManualCapture,
  selectWeightField,
  updateWeightDraft,
  selectWeightReason,
  saveManualWeight,
  cancelManualCapture,
  grossReadingUnavailable,
  dhanCheckConfigurationUnavailable,
  refreshGrossReading,
  receiveValidationResult,
  viewAuthorizationStatus,
  hideAuthorizationStatus,
  dismissMismatchAlert,
  reenterPhysicalMeasurements,
  refreshOtmStatus,
  continueToReadiness,
  returnToCheck,
  refreshTasks,
  returnToGateHome,
}

class GateOutActionEvent extends GateOutEvent {
  const GateOutActionEvent(
    this.action, {
    this.field,
    this.value,
    this.validationStatus,
  });

  final GateOutAction action;
  final String? field;
  final String? value;
  final GateOutValidationStatus? validationStatus;

  @override
  List<Object?> get props => [action, field, value, validationStatus];
}
