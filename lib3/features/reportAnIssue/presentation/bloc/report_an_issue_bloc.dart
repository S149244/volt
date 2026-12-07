import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_event.dart';
import 'package:volt/features/reportAnIssue/presentation/bloc/report_an_issue_state.dart';
import 'package:volt/features/reportAnIssue/repository/report_an_issue_repo.dart';

class ReportAnIssueBloc extends Bloc<ReportAnIssueEvent, ReportAnIssueState> {
  ReportAnIssueBloc({required this.repository})
    : super(const ReportAnIssueState()) {
    on<ReportAnIssueActionEvent>(_onAction);
  }

  final ReportAnIssueRepo repository;

  Future<void> _onAction(
    ReportAnIssueActionEvent event,
    Emitter<ReportAnIssueState> emit,
  ) async {
    switch (event.action) {
      case ReportAnIssueAction.toggleSearch:
        emit(state.copyWith(showSearch: !state.showSearch, clearMessage: true));
      case ReportAnIssueAction.search:
        emit(state.copyWith(query: event.value ?? '', clearMessage: true));
      case ReportAnIssueAction.setIncidentDateTime:
        emit(
          state.copyWith(
            incidentDateTime: event.value ?? '',
            clearMessage: true,
          ),
        );
      case ReportAnIssueAction.setLocation:
        emit(state.copyWith(location: event.value ?? '', clearMessage: true));
      case ReportAnIssueAction.setDescription:
        emit(
          state.copyWith(description: event.value ?? '', clearMessage: true),
        );
      case ReportAnIssueAction.capturePhoto:
        emit(state.copyWith(photoCaptured: true, clearMessage: true));
      case ReportAnIssueAction.viewEvidence:
        emit(state.copyWith(message: 'VIEW_EVIDENCE'));
      case ReportAnIssueAction.submitIncident:
        if (!repository.isComplete(
          incidentDateTime: state.incidentDateTime,
          location: state.location,
          description: state.description,
          photoCaptured: state.photoCaptured,
        )) {
          emit(state.copyWith(message: 'REQUIRED_FIELDS'));
          return;
        }
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await repository.submitReport(
          incidentDateTime: state.incidentDateTime,
          location: state.location,
          description: state.description,
        );
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            submitted: true,
            message: 'SUBMITTED',
          ),
        );
      case ReportAnIssueAction.contactSupport:
        emit(state.copyWith(message: 'CONTACT_SUPPORT'));
      case ReportAnIssueAction.backToAssignedWork:
        emit(state.copyWith(message: 'BACK'));
    }
  }
}
