import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_event.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_state.dart';
import 'package:volt/features/gateReport/repository/gate_report_repo.dart';

class GateReportBloc extends Bloc<GateReportEvent, GateReportState> {
  GateReportBloc({
    required this.repository,
    GateReportState initialState = const GateReportState(),
  }) : super(initialState) {
    on<GateReportActionEvent>(_onAction);
  }

  final GateReportRepo repository;

  Future<void> _onAction(
    GateReportActionEvent event,
    Emitter<GateReportState> emit,
  ) async {
    switch (event.action) {
      case GateReportAction.updateSearchQuery:
        emit(state.copyWith(searchQuery: event.value ?? ''));
      case GateReportAction.searchShipments:
        final query = event.value ?? state.searchQuery;
        if (query.trim().isEmpty) {
          emit(state.copyWith(searchStatus: GateReportSearchStatus.noMatches));
          return;
        }
        emit(
          state.copyWith(
            page: GateReportPage.findShipment,
            searchQuery: query,
            searchStatus: GateReportSearchStatus.searching,
          ),
        );
        final result = await repository.searchShipments(query);
        if (!emit.isDone) {
          emit(
            state.copyWith(
              searchStatus: result,
              selectedShipment: result == GateReportSearchStatus.found
                  ? query.trim().toUpperCase()
                  : null,
            ),
          );
        }
      case GateReportAction.clearSearch:
        emit(
          state.copyWith(
            searchQuery: '',
            searchClearToken: state.searchClearToken + 1,
            searchStatus: GateReportSearchStatus.idle,
          ),
        );
      case GateReportAction.openGateReporting:
        emit(
          state.copyWith(
            page: GateReportPage.findShipment,
            searchQuery: 'SHP-100245',
            searchStatus: GateReportSearchStatus.searching,
            selectedShipment: 'SHP-100245',
          ),
        );
        final result = await repository.searchShipments('SHP-100245');
        if (!emit.isDone) {
          emit(state.copyWith(searchStatus: result));
        }
      case GateReportAction.openAuthorisedMatch:
        emit(
          state.copyWith(
            page: GateReportPage.findShipment,
            searchQuery: 'SHP-100245',
            searchStatus: GateReportSearchStatus.multipleMatches,
          ),
        );
      case GateReportAction.selectShipment:
        if (event.value == null) return;
        emit(
          state.copyWith(
            selectedShipment: event.value,
            searchStatus: GateReportSearchStatus.found,
          ),
        );
      case GateReportAction.receiveSearchResult:
        if (event.searchStatus == null) return;
        emit(state.copyWith(searchStatus: event.searchStatus));
      case GateReportAction.refreshTasks:
        emit(state.copyWith(isLoading: true));
        await repository.refreshTasks();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      case GateReportAction.openPreEntryChecklist:
        if (state.searchStatus != GateReportSearchStatus.found) return;
        emit(
          state.copyWith(
            page: GateReportPage.preEntryChecklist,
            clearMessage: true,
          ),
        );
      case GateReportAction.completePreEntryChecklist:
        emit(
          state.copyWith(
            page: GateReportPage.reportedAtGate,
            checklistRequiresRecheck: false,
          ),
        );
      case GateReportAction.requireChecklistRecheck:
        emit(state.copyWith(checklistRequiresRecheck: true));
      case GateReportAction.acceptReportAtGate:
        if (state.page != GateReportPage.reportedAtGate ||
            !state.canReportAtGate) {
          return;
        }
        emit(state.copyWith(isConfirmationVisible: true));
      case GateReportAction.cancelConfirmation:
        emit(state.copyWith(isConfirmationVisible: false));
      case GateReportAction.submitReportAtGate:
        if (!state.isConfirmationVisible || !state.canReportAtGate) return;
        emit(
          state.copyWith(
            isConfirmationVisible: false,
            progress: GateReportProgress.submitting,
          ),
        );
        await repository.submitReportedAtGate();
        if (!emit.isDone) {
          emit(state.copyWith(progress: GateReportProgress.middlewarePending));
        }
      case GateReportAction.rejectVehicle:
        if (state.page != GateReportPage.reportedAtGate) return;
        emit(state.copyWith(isRejectionConfirmationVisible: true));
      case GateReportAction.cancelRejection:
        emit(state.copyWith(isRejectionConfirmationVisible: false));
      case GateReportAction.confirmRejectVehicle:
        if (!state.isRejectionConfirmationVisible) return;
        emit(
          state.copyWith(
            isRejectionConfirmationVisible: false,
            progress: GateReportProgress.rejected,
          ),
        );
      case GateReportAction.refreshStatus:
        if (state.progress != GateReportProgress.middlewarePending) return;
        emit(state.copyWith(isLoading: true));
        final status = await repository.refreshReportedAtGateStatus();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, progress: status));
        }
      case GateReportAction.backToOverview:
        emit(
          state.copyWith(
            page: GateReportPage.overview,
            searchStatus: GateReportSearchStatus.idle,
            clearMessage: true,
          ),
        );
      case GateReportAction.backToFindShipment:
        emit(state.copyWith(page: GateReportPage.findShipment));
      case GateReportAction.returnToChecklist:
        emit(state.copyWith(page: GateReportPage.preEntryChecklist));
      case GateReportAction.openSourceGateIn:
        emit(state.copyWith(message: 'OPEN_SOURCE_GATE_IN'));
      case GateReportAction.returnToGateHome:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
