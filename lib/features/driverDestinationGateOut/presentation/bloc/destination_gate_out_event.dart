import 'package:equatable/equatable.dart';

class DestinationGateOutEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DestinationGateOutAction {
  toggleSearch,
  search,
  tapPin,
  validatePin,
  confirmGateOut,
  cancelConfirmation,
}

class DestinationGateOutActionEvent extends DestinationGateOutEvent {
  DestinationGateOutActionEvent(this.action, {this.value});

  final DestinationGateOutAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
