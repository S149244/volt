import 'package:volt/features/loadingWork/presentation/bloc/loading_work_state.dart';

class LoadingWorkRepo {
  Future<void> recordLoadingStart() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<void> refreshLoadingStartStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<void> saveMaterialLine() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  Future<LoadingLineDecision> refreshOtmValidation({
    required int actualCases,
    required int plannedCases,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return actualCases == plannedCases
        ? LoadingLineDecision.accepted
        : LoadingLineDecision.rejected;
  }

  Future<void> submitLoadingCompleted() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  Future<LoadingCompletionStatus> refreshCompletionStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return LoadingCompletionStatus.acknowledged;
  }
}
