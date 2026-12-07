import 'package:equatable/equatable.dart';

class DestinationGateInEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum DestinationGateInAction {
  toggleSearch,
  search,
  enterPin,
  recordArrival,
  validateGateIn,
}

class DestinationGateInActionEvent extends DestinationGateInEvent {
  DestinationGateInActionEvent(this.action, {this.value});

  final DestinationGateInAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
