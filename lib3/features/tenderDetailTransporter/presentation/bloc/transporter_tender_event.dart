import 'package:equatable/equatable.dart';

class TransporterTenderEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum TransporterTenderAction {
  acceptTender,
  rejectTender,
  refreshStatus,
  backToTenders,
}

class TransporterTenderActionEvent extends TransporterTenderEvent {
  TransporterTenderActionEvent(this.action);

  final TransporterTenderAction action;

  @override
  List<Object> get props => [action];
}
