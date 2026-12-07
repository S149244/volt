import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_state.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';

class PendingPodBloc extends Bloc<PendingPodEvent, PendingPodState> {
  PendingPodBloc({required this.repository}) : super(const PendingPodState()) {
    on<PendingPodActionEvent>(_onAction);
  }

  final PODRepo repository;

  void _onAction(PendingPodActionEvent event, Emitter<PendingPodState> emit) {
    switch (event.action) {
      case PendingPodAction.selectRecord:
        final hasPod = event.hasPod;
        if (hasPod != null) {
          emit(state.copyWith(hasPod: hasPod, showRelatedStatus: false));
        }
      case PendingPodAction.viewRelatedStatus:
        emit(state.copyWith(showRelatedStatus: !state.showRelatedStatus));
      case PendingPodAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
      case PendingPodAction.refreshStatus:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
