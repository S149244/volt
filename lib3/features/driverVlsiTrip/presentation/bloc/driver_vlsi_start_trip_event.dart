import 'package:equatable/equatable.dart';

class DriverVlsiStartTripEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DriverVlsiStartTripAction {
  toggleSearch,
  search,
  updateOdometer,
  previewPhoto,
  retakePhoto,
  removePhoto,
  confirmStart,
  acknowledgeStart,
  cancelConfirmation,
}

class DriverVlsiStartTripActionEvent extends DriverVlsiStartTripEvent {
  DriverVlsiStartTripActionEvent(this.action, {this.value});

  final DriverVlsiStartTripAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
