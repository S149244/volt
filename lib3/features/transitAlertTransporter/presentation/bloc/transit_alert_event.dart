import 'package:equatable/equatable.dart';

class TransitAlertEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum TransitAlertAction { selectRecord, openTracking, backToWork }

class TransitAlertActionEvent extends TransitAlertEvent {
  TransitAlertActionEvent(this.action, {this.recordIndex});

  final TransitAlertAction action;
  final int? recordIndex;

  @override
  List<Object> get props => [action, ?recordIndex];
}
