import 'package:equatable/equatable.dart';

class DistributorGateInEvent extends Equatable {
  const DistributorGateInEvent();

  @override
  List<Object?> get props => [];
}

enum DistributorGateInAction {
  toggleSearch,
  search,
  toggleGateInPin,
  toggleGateOutPin,
  copyGateInPin,
  copyGateOutPin,
  shareApplicablePin,
}

class DistributorGateInActionEvent extends DistributorGateInEvent {
  const DistributorGateInActionEvent(this.action, {this.value});

  final DistributorGateInAction action;
  final String? value;

  @override
  List<Object?> get props => [action, value];
}
