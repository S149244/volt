import 'package:equatable/equatable.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_state.dart';

class GateReportEvent extends Equatable {
  const GateReportEvent();

  @override
  List<Object?> get props => [];
}

enum GateReportAction {
  updateSearchQuery,
  searchShipments,
  clearSearch,
  receiveSearchResult,
  refreshTasks,
  openGateReporting,
  openAuthorisedMatch,
  selectShipment,
  openPreEntryChecklist,
  completePreEntryChecklist,
  requireChecklistRecheck,
  acceptReportAtGate,
  cancelConfirmation,
  submitReportAtGate,
  rejectVehicle,
  cancelRejection,
  confirmRejectVehicle,
  refreshStatus,
  backToOverview,
  backToFindShipment,
  returnToChecklist,
  openSourceGateIn,
  returnToGateHome,
}

class GateReportActionEvent extends GateReportEvent {
  const GateReportActionEvent(this.action, {this.value, this.searchStatus});

  final GateReportAction action;
  final String? value;
  final GateReportSearchStatus? searchStatus;

  @override
  List<Object?> get props => [action, value, searchStatus];
}
