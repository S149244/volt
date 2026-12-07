import 'package:equatable/equatable.dart';

class ReportAnIssueEvent extends Equatable {
  @override
  List<Object> get props => [];
}

enum ReportAnIssueAction {
  toggleSearch,
  search,
  setIncidentDateTime,
  setLocation,
  setDescription,
  capturePhoto,
  viewEvidence,
  submitIncident,
  contactSupport,
  backToAssignedWork,
}

class ReportAnIssueActionEvent extends ReportAnIssueEvent {
  ReportAnIssueActionEvent(this.action, {this.value});

  final ReportAnIssueAction action;
  final String? value;

  @override
  List<Object> get props => [action, ?value];
}
