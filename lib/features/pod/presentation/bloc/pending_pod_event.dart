import 'package:equatable/equatable.dart';

class PendingPodEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum PendingPodAction { selectRecord, viewRelatedStatus, backToWork, refreshStatus }

class PendingPodActionEvent extends PendingPodEvent {
  PendingPodActionEvent(this.action, {this.hasPod});

  final PendingPodAction action;
  final bool? hasPod;

  @override
  List<Object> get props => [action, ?hasPod];
}
