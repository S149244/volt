import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/pod/presentation/bloc/pod_event.dart';
import 'package:volt/features/pod/presentation/bloc/pod_state.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';

class PODBloc extends Bloc<PODEvent, PODState> {
  PODBloc({required this.repository}) : super(const PODState()) {
    on<PODActionEvent>(_onAction);
  }

  final PODRepo repository;

  void _onAction(PODActionEvent event, Emitter<PODState> emit) {
    switch (event.action) {
      case PODAction.selectRecord:
        final hasPod = event.hasPod;
        if (hasPod != null) {
          emit(state.copyWith(hasPod: hasPod, showRelatedStatus: false));
        }
      case PODAction.viewRelatedStatus:
        emit(state.copyWith(showRelatedStatus: !state.showRelatedStatus));
      case PODAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
      case PODAction.refreshStatus:
        emit(state.copyWith(clearMessage: true));
    }
  }
}
