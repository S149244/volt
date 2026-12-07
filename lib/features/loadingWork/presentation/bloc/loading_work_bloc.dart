import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_event.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_state.dart';
import 'package:volt/features/loadingWork/repository/loading_work_repo.dart';

class LoadingWorkBloc extends Bloc<LoadingWorkEvent, LoadingWorkState> {
  LoadingWorkBloc({
    required this.repository,
    LoadingWorkState initialState = const LoadingWorkState(),
  }) : super(initialState) {
    on<LoadingWorkActionEvent>(_onAction);
  }

  final LoadingWorkRepo repository;

  Future<void> _onAction(
    LoadingWorkActionEvent event,
    Emitter<LoadingWorkState> emit,
  ) async {
    switch (event.action) {
      case LoadingWorkAction.recordLoadingStart:
        if (state.loadingStartStatus != LoadingStartStatus.notStarted) return;
        emit(state.copyWith(isStartConfirmationVisible: true));
      case LoadingWorkAction.confirmLoadingStart:
        if (!state.isStartConfirmationVisible) return;
        emit(
          state.copyWith(
            isStartConfirmationVisible: false,
            loadingStartStatus: LoadingStartStatus.submitting,
          ),
        );
        await repository.recordLoadingStart();
        if (!emit.isDone) {
          emit(state.copyWith(loadingStartStatus: LoadingStartStatus.pending));
        }
      case LoadingWorkAction.cancelLoadingStart:
        emit(state.copyWith(isStartConfirmationVisible: false));
      case LoadingWorkAction.refreshStatus:
        if (state.loadingStartStatus == LoadingStartStatus.pending) {
          emit(state.copyWith(isLoading: true));
          await repository.refreshLoadingStartStatus();
          if (!emit.isDone) {
            emit(
              state.copyWith(
                isLoading: false,
                loadingStartStatus: LoadingStartStatus.acknowledged,
              ),
            );
          }
        } else if (state.completionStatus == LoadingCompletionStatus.pending) {
          emit(state.copyWith(isLoading: true));
          final result = await repository.refreshCompletionStatus();
          if (!emit.isDone) {
            emit(state.copyWith(isLoading: false, completionStatus: result));
          }
        }
      case LoadingWorkAction.openMaterials:
        emit(state.copyWith(page: LoadingWorkPage.materials));
      case LoadingWorkAction.openMaterialReview:
        emit(state.copyWith(page: LoadingWorkPage.materialReview));
      case LoadingWorkAction.openMaterialEditor:
        emit(state.copyWith(page: LoadingWorkPage.editMaterial));
      case LoadingWorkAction.adjustActualQuantity:
        final current = state.actualCases;
        final delta = event.delta;
        if (current == null || delta == null) return;
        emit(
          state.copyWith(
            actualQuantityDraft: '${current + delta}',
            lineDecision: LoadingLineDecision.draft,
          ),
        );
      case LoadingWorkAction.updateActualQuantity:
        if (event.value == null) return;
        emit(
          state.copyWith(
            actualQuantityDraft: event.value!,
            lineDecision: LoadingLineDecision.draft,
          ),
        );
      case LoadingWorkAction.selectVarianceReason:
        emit(state.copyWith(varianceReason: event.value ?? ''));
      case LoadingWorkAction.validateAndSaveLine:
        if (!state.canSaveLine) return;
        emit(
          state.copyWith(
            isLoading: true,
            page: LoadingWorkPage.record,
            lineDecision: LoadingLineDecision.pending,
          ),
        );
        await repository.saveMaterialLine();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              lineDecision: LoadingLineDecision.pending,
            ),
          );
        }
      case LoadingWorkAction.refreshOtmValidation:
        if (state.lineDecision != LoadingLineDecision.pending) return;
        emit(state.copyWith(isLoading: true));
        final decision = await repository.refreshOtmValidation(
          actualCases: state.actualCases ?? 0,
          plannedCases: state.plannedCases,
        );
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, lineDecision: decision));
        }
      case LoadingWorkAction.receiveOtmDecision:
        final decision = event.lineDecision;
        if (decision == null) return;
        emit(state.copyWith(lineDecision: decision));
      case LoadingWorkAction.correctRejectedLine:
        if (state.lineDecision != LoadingLineDecision.rejected) return;
        emit(
          state.copyWith(
            page: LoadingWorkPage.editMaterial,
            lineDecision: LoadingLineDecision.draft,
          ),
        );
      case LoadingWorkAction.openWorklist:
        emit(state.copyWith(page: LoadingWorkPage.worklist));
      case LoadingWorkAction.selectShipment:
        if (event.value == 'SHP-100246') {
          emit(
            state.copyWith(
              page: LoadingWorkPage.record,
              shipmentId: 'SHP-100246',
              truckNumber: 'HR 38 CD 7890',
              driverName: 'Amit Sharma',
              origin: 'Agra',
              destination: 'Jaipur Hub',
              dockNumber: 'DOCK-02',
              checkerName: 'Kavita Singh',
              arrivalTime: '09:30 IST',
              plannedCases: 96,
              actualQuantityDraft: '96',
              loadingStartStatus: LoadingStartStatus.acknowledged,
              lineDecision: LoadingLineDecision.accepted,
              completionStatus: LoadingCompletionStatus.ready,
              varianceReason: '',
            ),
          );
        } else {
          emit(state.copyWith(page: LoadingWorkPage.record));
        }
      case LoadingWorkAction.backToRecord:
        emit(state.copyWith(page: LoadingWorkPage.record));
      case LoadingWorkAction.backToMaterialList:
        emit(state.copyWith(page: LoadingWorkPage.materials));
      case LoadingWorkAction.backToMaterialReview:
        emit(state.copyWith(page: LoadingWorkPage.materialReview));
      case LoadingWorkAction.reviewAndComplete:
        if (!state.canCompleteLoading) return;
        emit(state.copyWith(page: LoadingWorkPage.completionReview));
      case LoadingWorkAction.confirmLoadingCompleted:
        if (state.page != LoadingWorkPage.completionReview ||
            !state.canCompleteLoading) {
          return;
        }
        await _submitCompletion(emit);
      case LoadingWorkAction.retryLoadingCompleted:
        if (state.completionStatus != LoadingCompletionStatus.rejected ||
            !state.canCompleteLoading) {
          return;
        }
        await _submitCompletion(emit);
      case LoadingWorkAction.keepDraft:
        emit(state.copyWith(page: LoadingWorkPage.worklist));
    }
  }

  Future<void> _submitCompletion(Emitter<LoadingWorkState> emit) async {
    emit(
      state.copyWith(
        page: LoadingWorkPage.record,
        completionStatus: LoadingCompletionStatus.submitting,
      ),
    );
    await repository.submitLoadingCompleted();
    if (!emit.isDone) {
      emit(state.copyWith(completionStatus: LoadingCompletionStatus.pending));
    }
  }
}
