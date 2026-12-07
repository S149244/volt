import 'package:equatable/equatable.dart';

class DriverVlsiStopTripEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DriverVlsiStopTripAction {
  toggleSearch,
  search,
  openFirstDropGateIn,
  markFirstDropGateInComplete,
  startFinalStop,
  updateFinalOdometer,
  captureFinalOdometerPhoto,
  viewFinalOdometerEvidence,
  validateFinalStop,
  confirmFinalStop,
  cancelFinalStopConfirmation,
}

class DriverVlsiStopTripActionEvent extends DriverVlsiStopTripEvent {
  DriverVlsiStopTripActionEvent(this.action, {this.value});

  final DriverVlsiStopTripAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
