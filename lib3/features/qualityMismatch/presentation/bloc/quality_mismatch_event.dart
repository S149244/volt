import 'package:equatable/equatable.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_state.dart';

class QualityMismatchEvent extends Equatable {
  const QualityMismatchEvent();

  @override
  List<Object> get props => [];
}

enum QualityMismatchAction {
  dismissMismatchAlert,
  openMeasurementEntry,
  closeMeasurementEntry,
  submitMeasurement,
  refreshOtmStatus,
  receiveOtmStatus,
  openGateOutReadiness,
}

class QualityMismatchActionEvent extends QualityMismatchEvent {
  const QualityMismatchActionEvent(
    this.action, {
    this.measuredQuantity,
    this.otmDecision,
    this.clearanceConfirmedAt,
  });

  final QualityMismatchAction action;
  final int? measuredQuantity;
  final OtmQuantityDecision? otmDecision;
  final String? clearanceConfirmedAt;

  @override
  List<Object> get props => [
    action,
    ?measuredQuantity,
    ?otmDecision,
    ?clearanceConfirmedAt,
  ];
}
