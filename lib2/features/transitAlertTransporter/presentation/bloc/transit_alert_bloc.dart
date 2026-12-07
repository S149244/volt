import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_event.dart';
import 'package:volt/features/transitAlertTransporter/presentation/bloc/transit_alert_state.dart';
import 'package:volt/features/transitAlertTransporter/repository/transit_alert_repo.dart';

class TransitAlertBloc extends Bloc<TransitAlertEvent, TransitAlertState> {
  TransitAlertBloc({required this.repository})
    : super(const TransitAlertState()) {
    on<TransitAlertActionEvent>(_onAction);
  }

  final TransitAlertRepo repository;

  void _onAction(
    TransitAlertActionEvent event,
    Emitter<TransitAlertState> emit,
  ) {
    switch (event.action) {
      case TransitAlertAction.selectRecord:
        final index = event.recordIndex;
        if (index != null && index >= 0 && index < 4) {
          emit(state.copyWith(selectedRecord: index));
        }
      case TransitAlertAction.openTracking:
        emit(state.copyWith(trackingOpened: true));
      case TransitAlertAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
