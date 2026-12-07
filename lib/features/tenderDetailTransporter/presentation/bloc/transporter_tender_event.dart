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
  TransporterTenderActionEvent(this.action, {this.reason});

  final TransporterTenderAction action;
  final String? reason;

  @override
  List<Object> get props => [action, reason ?? ''];
}
