import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_event.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_state.dart';
import 'package:volt/features/tenderDetailTransporter/repository/transporter_tender_repo.dart';

class TransporterTenderBloc
    extends Bloc<TransporterTenderEvent, TransporterTenderState> {
  TransporterTenderBloc({required this.repository})
    : super(const TransporterTenderState()) {
    on<TransporterTenderActionEvent>(_onAction);
  }

  final TransporterTenderRepo repository;

  Future<void> _onAction(
    TransporterTenderActionEvent event,
    Emitter<TransporterTenderState> emit,
  ) async {
    switch (event.action) {
      case TransporterTenderAction.acceptTender:
      case TransporterTenderAction.rejectTender:
        final decision = event.action == TransporterTenderAction.acceptTender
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
      case TransporterTenderAction.refreshStatus:
        emit(state.copyWith(isLoading: true));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false, responseReceived: true));
        }
      case TransporterTenderAction.backToTenders:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
