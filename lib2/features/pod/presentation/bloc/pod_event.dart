import 'package:equatable/equatable.dart';

class PODEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum PODAction { selectRecord, viewRelatedStatus, backToWork, refreshStatus }

class PODActionEvent extends PODEvent {
  PODActionEvent(this.action, {this.hasPod});

  final PODAction action;
  final bool? hasPod;

  @override
  List<Object> get props => [action, ?hasPod];
}
