import 'package:equatable/equatable.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_state.dart';

class LoadingWorkEvent extends Equatable {
  const LoadingWorkEvent();

  @override
  List<Object?> get props => [];
}

enum LoadingWorkAction {
  recordLoadingStart,
  confirmLoadingStart,
  cancelLoadingStart,
  refreshStatus,
  openMaterials,
  openMaterialReview,
  openMaterialEditor,
  adjustActualQuantity,
  updateActualQuantity,
  selectVarianceReason,
  validateAndSaveLine,
  refreshOtmValidation,
  receiveOtmDecision,
  correctRejectedLine,
  openWorklist,
  selectShipment,
  backToRecord,
  backToMaterialList,
  backToMaterialReview,
  reviewAndComplete,
  confirmLoadingCompleted,
  retryLoadingCompleted,
  keepDraft,
}

class LoadingWorkActionEvent extends LoadingWorkEvent {
  const LoadingWorkActionEvent(
    this.action, {
    this.value,
    this.delta,
    this.lineDecision,
  });

  final LoadingWorkAction action;
  final String? value;
  final int? delta;
  final LoadingLineDecision? lineDecision;

  @override
  List<Object?> get props => [action, value, delta, lineDecision];
}
