import 'package:volt/features/gateReport/presentation/bloc/gate_report_state.dart';

class GateReportRepo {
  Future<void> refreshTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  Future<GateReportSearchStatus> searchShipments(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return query.trim().toUpperCase() == 'SHP-100245'
        ? GateReportSearchStatus.found
        : GateReportSearchStatus.noMatches;
  }

  Future<void> submitReportedAtGate() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<GateReportProgress> refreshReportedAtGateStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return GateReportProgress.acknowledged;
  }
}
