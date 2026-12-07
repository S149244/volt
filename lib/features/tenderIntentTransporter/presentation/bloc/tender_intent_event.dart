import 'package:equatable/equatable.dart';

class TenderIntentEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum TenderIntentAction {
  acceptTender,
  rejectTender,
  refreshStatus,
  backToTenders,
}

class TenderIntentActionEvent extends TenderIntentEvent {
  TenderIntentActionEvent(this.action);

  final TenderIntentAction action;

  @override
  List<Object> get props => [action];
}
