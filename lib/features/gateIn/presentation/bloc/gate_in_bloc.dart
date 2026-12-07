import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_event.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_state.dart';
import 'package:volt/features/gateIn/repository/gate_in_repo.dart';

class GateInBloc extends Bloc<GateInEvent, GateInState> {
  GateInBloc({
    required this.repository,
    GateInState initialState = const GateInState(),
  }) : super(initialState) {
    on<GateInActionEvent>(_onAction);
  }

  final GateInRepo repository;

  Future<void> _onAction(
    GateInActionEvent event,
    Emitter<GateInState> emit,
  ) async {
    switch (event.action) {
      case GateInAction.searchShipments:
        emit(state.copyWith(searchQuery: event.value ?? ''));
      case GateInAction.clearSearch:
        emit(
          state.copyWith(
            searchQuery: '',
            searchClearToken: state.searchClearToken + 1,
          ),
        );
      case GateInAction.openRecord:
        emit(state.copyWith(page: GateInPage.record, clearMessage: true));
      case GateInAction.openWeightCapture:
        if (state.page != GateInPage.record ||
            state.progress != GateInProgress.ready ||
            !state.manualFallbackAuthorized) {
          return;
        }
        emit(
          state.copyWith(
            page: GateInPage.weightCapture,
            weightSource: GateInWeightSource.manualFallback,
            tareWeightDraft: state.selectedWeightField == GateInWeightField.tare
                ? state.savedTareWeight
                : null,
            grossWeightDraft:
                state.selectedWeightField == GateInWeightField.gross
                ? state.savedGrossWeight
                : null,
            reason: state.selectedWeightField == GateInWeightField.tare
                ? state.savedReason
                : state.savedGrossReason,
          ),
        );
      case GateInAction.selectWeightField:
        if (state.page != GateInPage.weightCapture) return;
        final field = event.value == 'gross'
            ? GateInWeightField.gross
            : GateInWeightField.tare;
        emit(
          state.copyWith(
            selectedWeightField: field,
            weightSource: GateInWeightSource.manualFallback,
            tareWeightDraft: field == GateInWeightField.tare
                ? state.savedTareWeight
                : null,
            grossWeightDraft: field == GateInWeightField.gross
                ? state.savedGrossWeight
                : null,
            reason: field == GateInWeightField.tare
                ? state.savedReason
                : state.savedGrossReason,
          ),
        );
      case GateInAction.returnToTaskList:
        emit(state.copyWith(page: GateInPage.taskList));
      case GateInAction.updateTareWeight:
        if (state.page != GateInPage.weightCapture) return;
        if (event.value == null) return;
        emit(state.copyWith(tareWeightDraft: event.value));
      case GateInAction.updateGrossWeight:
        if (state.page != GateInPage.weightCapture) return;
        if (event.value == null) return;
        emit(state.copyWith(grossWeightDraft: event.value));
      case GateInAction.updateReason:
        if (state.page != GateInPage.weightCapture) return;
        emit(state.copyWith(reason: event.value ?? ''));
      case GateInAction.addFortyKg:
        if (state.page != GateInPage.weightCapture) return;
        final currentWeight = state.parsedWeight;
        if (currentWeight == null) return;
        if (state.selectedWeightField == GateInWeightField.tare) {
          emit(state.copyWith(tareWeightDraft: '${currentWeight + 40}'));
        } else {
          emit(state.copyWith(grossWeightDraft: '${currentWeight + 40}'));
        }
      case GateInAction.selectReason:
        if (state.page != GateInPage.weightCapture) return;
        emit(state.copyWith(reason: event.value ?? ''));
      case GateInAction.saveWeight:
        if (state.page != GateInPage.weightCapture ||
            !state.manualFallbackAuthorized ||
            !state.isWeightValid ||
            state.reason.trim().isEmpty) {
          return;
        }
        if (state.selectedWeightField == GateInWeightField.tare) {
          emit(
            state.copyWith(
              page: GateInPage.record,
              savedTareWeight: '${state.parsedWeight}',
              savedTareCapturedAt: _manualCaptureTime(),
              tareWeightDraft: '${state.parsedWeight}',
              savedReason: state.reason,
              weightSource: GateInWeightSource.weighbridge,
            ),
          );
        } else {
          emit(
            state.copyWith(
              page: GateInPage.record,
              savedGrossWeight: '${state.parsedWeight}',
              savedGrossCapturedAt: _manualCaptureTime(),
              grossWeightDraft: '${state.parsedWeight}',
              savedGrossReason: state.reason,
              weightSource: GateInWeightSource.weighbridge,
            ),
          );
        }
      case GateInAction.cancelWeightEdit:
        emit(
          state.copyWith(
            page: GateInPage.record,
            weightSource: GateInWeightSource.weighbridge,
            tareWeightDraft: state.selectedWeightField == GateInWeightField.tare
                ? state.savedTareWeight
                : null,
            grossWeightDraft:
                state.selectedWeightField == GateInWeightField.gross
                ? state.savedGrossWeight
                : null,
            reason: state.selectedWeightField == GateInWeightField.tare
                ? state.savedReason
                : state.savedGrossReason,
          ),
        );
      case GateInAction.enableManualFallback:
        if (state.page != GateInPage.record ||
            state.progress != GateInProgress.ready ||
            !state.manualFallbackAuthorized) {
          return;
        }
        emit(
          state.copyWith(
            page: GateInPage.weightCapture,
            weightSource: GateInWeightSource.manualFallback,
            tareWeightDraft: state.selectedWeightField == GateInWeightField.tare
                ? state.savedTareWeight
                : null,
            grossWeightDraft:
                state.selectedWeightField == GateInWeightField.gross
                ? state.savedGrossWeight
                : null,
            reason: '',
          ),
        );
      case GateInAction.weighbridgeReadingUnavailable:
        if (state.page != GateInPage.weightCapture) return;
        emit(
          state.copyWith(
            weightSource: GateInWeightSource.unavailable,
            tareWeightDraft: state.selectedWeightField == GateInWeightField.tare
                ? ''
                : null,
            grossWeightDraft:
                state.selectedWeightField == GateInWeightField.gross
                ? ''
                : null,
          ),
        );
      case GateInAction.confirmGateIn:
        if (state.page != GateInPage.record || !state.canConfirmGateIn) return;
        emit(state.copyWith(isConfirmationVisible: true));
      case GateInAction.cancelConfirmation:
        emit(state.copyWith(isConfirmationVisible: false));
      case GateInAction.submitGateIn:
        if (state.page != GateInPage.record ||
            !state.isConfirmationVisible ||
            !state.canConfirmGateIn) {
          return;
        }
        emit(
          state.copyWith(
            isConfirmationVisible: false,
            progress: GateInProgress.submitting,
          ),
        );
        await repository.submitGateIn();
        if (!emit.isDone) {
          emit(state.copyWith(progress: GateInProgress.awaitingOtm));
        }
      case GateInAction.refreshTasks:
        emit(state.copyWith(isLoading: true));
        await repository.refreshTasks();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      case GateInAction.refreshStatus:
        if (state.page != GateInPage.record ||
            (state.progress != GateInProgress.awaitingOtm &&
                state.progress != GateInProgress.acknowledged)) {
          return;
        }
        emit(state.copyWith(isLoading: true));
        final progress = await repository.refreshStatus();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, progress: progress));
        }
      case GateInAction.refreshWeighbridgeReadings:
        if (state.isLoading || state.progress != GateInProgress.ready) return;
        emit(state.copyWith(isLoading: true));
        final readings = await repository.refreshWeighbridgeReadings();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              tareWeightDraft: readings.tareWeight,
              grossWeightDraft: readings.grossWeight,
              savedTareWeight: readings.tareWeight,
              savedTareCapturedAt: readings.capturedAt,
              savedGrossWeight: readings.grossWeight,
              savedGrossCapturedAt: readings.capturedAt,
              savedReason: '',
              savedGrossReason: '',
              reason: '',
              weightSource: GateInWeightSource.weighbridge,
              weighbridgeReadingsRefreshed: true,
            ),
          );
        }
      case GateInAction.returnToGateHome:
        emit(state.copyWith(message: 'DONE'));
    }
  }

  String _manualCaptureTime() {
    final time = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.day} ${months[time.month - 1]} ${time.year}, $hour:$minute IST';
  }
}
