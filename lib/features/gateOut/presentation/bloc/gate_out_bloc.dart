import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_event.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';
import 'package:volt/features/gateOut/repository/gate_out_repo.dart';

class GateOutBloc extends Bloc<GateOutEvent, GateOutState> {
  GateOutBloc({
    required this.repository,
    GateOutState initialState = const GateOutState(),
  }) : super(initialState) {
    on<GateOutActionEvent>(_onAction);
  }

  final GateOutRepo repository;

  Future<void> _onAction(
    GateOutActionEvent event,
    Emitter<GateOutState> emit,
  ) async {
    switch (event.action) {
      case GateOutAction.searchShipments:
        emit(state.copyWith(searchQuery: event.value ?? ''));
      case GateOutAction.clearSearch:
        emit(
          state.copyWith(
            searchQuery: '',
            searchClearToken: state.searchClearToken + 1,
          ),
        );
      case GateOutAction.openCheck:
        emit(
          state.copyWith(page: GateOutPage.grossDhanCheck, clearMessage: true),
        );
      case GateOutAction.openManualCapture:
        if (state.page != GateOutPage.grossDhanCheck ||
            !state.manualCaptureAuthorized ||
            state.isSubmitting) {
          return;
        }
        emit(
          state.copyWith(
            page: GateOutPage.weightCapture,
            selectedWeightField: GateOutWeightField.tare,
            weightDraft: state.tareWeight,
            weightReason: state.tareReason,
          ),
        );
      case GateOutAction.selectWeightField:
        if (state.page != GateOutPage.weightCapture) return;
        final field = event.field == 'gross'
            ? GateOutWeightField.gross
            : GateOutWeightField.tare;
        emit(
          state.copyWith(
            selectedWeightField: field,
            weightDraft: field == GateOutWeightField.tare
                ? state.tareWeight
                : state.grossWeight,
            weightReason: field == GateOutWeightField.tare
                ? state.tareReason
                : state.grossReason,
          ),
        );
      case GateOutAction.updateWeightDraft:
        if (state.page != GateOutPage.weightCapture || event.value == null) {
          return;
        }
        emit(state.copyWith(weightDraft: event.value));
      case GateOutAction.selectWeightReason:
        if (state.page != GateOutPage.weightCapture) return;
        emit(state.copyWith(weightReason: event.value ?? ''));
      case GateOutAction.saveManualWeight:
        if (state.page != GateOutPage.weightCapture ||
            !state.canSaveManualWeight) {
          return;
        }
        if (state.selectedWeightField == GateOutWeightField.tare) {
          emit(
            state.copyWith(
              page: GateOutPage.grossDhanCheck,
              tareWeight:
                  '${int.parse(state.weightDraft.replaceAll(',', '').trim())}',
              tareCapturedAt: _manualCaptureTime(),
              tareReason: state.weightReason,
              weighbridgeReadingsRefreshed: false,
            ),
          );
        } else {
          emit(
            state.copyWith(
              page: GateOutPage.grossDhanCheck,
              grossWeight:
                  '${int.parse(state.weightDraft.replaceAll(',', '').trim())}',
              grossCapturedAt: _manualCaptureTime(),
              grossReason: state.weightReason,
              grossReadingAvailable: true,
              weighbridgeReadingsRefreshed: false,
            ),
          );
        }
      case GateOutAction.cancelManualCapture:
        emit(state.copyWith(page: GateOutPage.grossDhanCheck));
      case GateOutAction.backToTaskList:
        emit(state.copyWith(page: GateOutPage.taskList));
      case GateOutAction.updateQuantity:
        if (event.field == null || event.value == null) return;
        final updatedDraft = Map<String, String>.of(state.physicalQuantityDraft)
          ..[event.field!] = event.value!;
        emit(
          state.copyWith(
            physicalQuantityDraft: updatedDraft,
            validationStatus: GateOutValidationStatus.notCalculated,
            authorizationStatusVisible: false,
            mismatchDialogVisible: false,
          ),
        );
      case GateOutAction.calculateQuantity:
        final total = state.totalPhysicalCases;
        if (!state.canCalculate || total == null) return;
        emit(
          state.copyWith(
            isSubmitting: true,
            validationStatus: GateOutValidationStatus.awaitingValidation,
            authorizationStatusVisible: false,
            mismatchDialogVisible: false,
          ),
        );
        final validationResult = await repository.validatePhysicalQuantity(
          total,
        );
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isSubmitting: false,
              validationStatus: validationResult,
            ),
          );
        }
      case GateOutAction.grossReadingUnavailable:
        emit(state.copyWith(grossReadingAvailable: false));
      case GateOutAction.dhanCheckConfigurationUnavailable:
        emit(state.copyWith(dhanCheckConfigured: false));
      case GateOutAction.refreshGrossReading:
        if (state.isLoading || state.isSubmitting) return;
        emit(state.copyWith(isLoading: true));
        final readings = await repository.refreshGrossReading();
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              grossReadingAvailable: true,
              tareWeight: readings.tareWeight,
              tareCapturedAt: readings.tareCapturedAt,
              grossWeight: readings.grossWeight,
              grossCapturedAt: readings.grossCapturedAt,
              tareReason: '',
              grossReason: '',
              weighbridgeReadingsRefreshed: true,
            ),
          );
        }
      case GateOutAction.receiveValidationResult:
        if (event.validationStatus == null) return;
        emit(
          state.copyWith(
            isSubmitting: false,
            validationStatus: event.validationStatus!,
          ),
        );
      case GateOutAction.viewAuthorizationStatus:
        if (state.validationStatus != GateOutValidationStatus.mismatch) return;
        emit(
          state.copyWith(
            authorizationStatusVisible: true,
            mismatchDialogVisible: true,
          ),
        );
      case GateOutAction.hideAuthorizationStatus:
        emit(
          state.copyWith(
            authorizationStatusVisible: false,
            mismatchDialogVisible: false,
          ),
        );
      case GateOutAction.dismissMismatchAlert:
        emit(state.copyWith(mismatchDialogVisible: false));
      case GateOutAction.reenterPhysicalMeasurements:
        emit(
          state.copyWith(
            validationStatus: GateOutValidationStatus.notCalculated,
            authorizationStatusVisible: false,
            mismatchDialogVisible: false,
          ),
        );
      case GateOutAction.refreshOtmStatus:
        if (state.validationStatus != GateOutValidationStatus.mismatch ||
            state.isLoading) {
          return;
        }
        emit(state.copyWith(isLoading: true));
        await repository.refreshAuthorizationStatus();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      case GateOutAction.continueToReadiness:
        if (state.validationStatus != GateOutValidationStatus.match) return;
        emit(state.copyWith(page: GateOutPage.readiness));
      case GateOutAction.returnToCheck:
        emit(state.copyWith(page: GateOutPage.grossDhanCheck));
      case GateOutAction.refreshTasks:
        emit(state.copyWith(isLoading: true));
        await repository.refreshTasks();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      case GateOutAction.returnToGateHome:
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
