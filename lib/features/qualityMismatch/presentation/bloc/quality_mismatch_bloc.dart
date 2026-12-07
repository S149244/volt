import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_event.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_state.dart';
import 'package:volt/features/qualityMismatch/repository/quality_mismatch_repo.dart';

class QualityMismatchBloc
    extends Bloc<QualityMismatchEvent, QualityMismatchState> {
  QualityMismatchBloc({
    required this.repository,
    QualityMismatchState initialState = const QualityMismatchState(),
  }) : super(initialState) {
    on<QualityMismatchActionEvent>(_onAction);
  }

  final QualityMismatchRepo repository;

  Future<void> _onAction(
    QualityMismatchActionEvent event,
    Emitter<QualityMismatchState> emit,
  ) async {
    switch (event.action) {
      case QualityMismatchAction.dismissMismatchAlert:
        emit(state.copyWith(showMismatchAlert: false));
      case QualityMismatchAction.openMeasurementEntry:
        emit(state.copyWith(showMeasurementEntry: true));
      case QualityMismatchAction.closeMeasurementEntry:
        emit(state.copyWith(showMeasurementEntry: false));
      case QualityMismatchAction.submitMeasurement:
        final quantity = event.measuredQuantity;
        if (quantity == null || quantity <= 0) return;
        emit(
          state.copyWith(
            physicalQuantity: quantity,
            showMeasurementEntry: false,
            otmDecision: OtmQuantityDecision.reviewPending,
            clearClearanceConfirmedAt: true,
          ),
        );
      case QualityMismatchAction.refreshOtmStatus:
        emit(state.copyWith(isLoading: true));
        await repository.refreshOtmStatus();
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
      case QualityMismatchAction.receiveOtmStatus:
        final decision = event.otmDecision;
        if (decision == null) return;
        emit(
          state.copyWith(
            otmDecision: decision,
            clearanceConfirmedAt: event.clearanceConfirmedAt,
            clearClearanceConfirmedAt:
                decision != OtmQuantityDecision.acknowledgedClearance,
          ),
        );
      case QualityMismatchAction.openGateOutReadiness:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
