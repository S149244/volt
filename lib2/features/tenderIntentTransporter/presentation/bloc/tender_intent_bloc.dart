import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_event.dart';
import 'package:volt/features/tenderIntentTransporter/presentation/bloc/tender_intent_state.dart';
import 'package:volt/features/tenderIntentTransporter/repository/tender_intent_repo.dart';

class TenderIntentBloc
    extends Bloc<TenderIntentEvent, TenderIntentState> {
  TenderIntentBloc({required this.repository})
    : super(const TenderIntentState()) {
    on<TenderIntentActionEvent>(_onAction);
  }

  final TenderIntentRepo repository;

  Future<void> _onAction(
      TenderIntentActionEvent event,
    Emitter<TenderIntentState> emit,
  ) async {
    switch (event.action) {
      case TenderIntentAction.acceptTender:
      case TenderIntentAction.rejectTender:
        final decision = event.action == TenderIntentAction.acceptTender
            ? 'Accepted'
            : 'Rejected';
        emit(
          state.copyWith(
            isLoading: true,
            decision: decision,
            responseReceived: false,
          ),
        );
        await Future<void>.delayed(const Duration(seconds: 1));
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, responseReceived: true));
        }
      case TenderIntentAction.refreshStatus:
        emit(state.copyWith(isLoading: true));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, responseReceived: true));
        }
      case TenderIntentAction.backToTenders:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
