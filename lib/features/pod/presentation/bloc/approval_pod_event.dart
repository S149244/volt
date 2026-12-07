import 'package:equatable/equatable.dart';

class ApprovalPodEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum ApprovalPodAction { selectRecord, viewRelatedStatus, backToWork, refreshStatus }

class ApprovalPodActionEvent extends ApprovalPodEvent {
  ApprovalPodActionEvent(this.action, {this.hasPod});

  final ApprovalPodAction action;
  final bool? hasPod;

  @override
  List<Object> get props => [action, ?hasPod];
}
