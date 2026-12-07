import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/approval_pod_state.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';

class ApprovalPodBloc extends Bloc<ApprovalPodEvent, ApprovalPodState> {
  ApprovalPodBloc({required this.repository}) : super(const ApprovalPodState()) {
    on<ApprovalPodActionEvent>(_onAction);
  }

  final PODRepo repository;

  void _onAction(ApprovalPodActionEvent event, Emitter<ApprovalPodState> emit) {
    switch (event.action) {
      case ApprovalPodAction.selectRecord:
        final hasPod = event.hasPod;
        if (hasPod != null) {
          emit(state.copyWith(hasPod: hasPod, showRelatedStatus: false));
        }
      case ApprovalPodAction.viewRelatedStatus:
        emit(state.copyWith(showRelatedStatus: !state.showRelatedStatus));
      case ApprovalPodAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
      case ApprovalPodAction.refreshStatus:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
