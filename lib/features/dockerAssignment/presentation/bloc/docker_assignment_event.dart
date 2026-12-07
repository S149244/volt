import 'package:equatable/equatable.dart';

class DockerAssignmentEvent extends Equatable {
  const DockerAssignmentEvent();

  @override
  List<Object?> get props => [];
}

enum DockerAssignmentAction {
  beginEditingFinalDock,
  updateFinalDock,
  clearFinalDock,
  finishEditingFinalDock,
  cancelEditingFinalDock,
  useOriginalDock,
  selectOverrideReason,
  recordDockArrival,
  confirmDockOverrideAndRecord,
  cancelOverride,
  assignmentUnavailable,
  refreshAssignment,
  refreshArrivalStatus,
  openDockSideInspection,
  backToAssignment,
  returnToAssignedWork,
}

class DockerAssignmentActionEvent extends DockerAssignmentEvent {
  const DockerAssignmentActionEvent(this.action, {this.value});

  final DockerAssignmentAction action;
  final String? value;

  @override
  List<Object?> get props => [action, value];
}
