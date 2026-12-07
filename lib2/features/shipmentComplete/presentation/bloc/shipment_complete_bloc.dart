import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_event.dart';
import 'package:volt/features/shipmentComplete/presentation/bloc/shipment_complete_state.dart';
import 'package:volt/features/shipmentComplete/repository/shipment_complete_repo.dart';

class ShipmentCompleteBloc
    extends Bloc<ShipmentCompleteEvent, ShipmentCompleteState> {
  ShipmentCompleteBloc({required this.repository})
    : super(const ShipmentCompleteState()) {
    on<ShipmentCompleteActionEvent>(_onAction);
  }

  final ShipmentCompleteRepo repository;

  Future<void> _onAction(
    ShipmentCompleteActionEvent event,
    Emitter<ShipmentCompleteState> emit,
  ) async {
    switch (event.action) {
      case ShipmentCompleteAction.selectRecord:
        final index = event.recordIndex;
        if (index != null && index >= 0 && index < 3) {
          emit(state.copyWith(selectedRecord: index));
        }
      case ShipmentCompleteAction.openShipment:
        emit(state.copyWith(showDetail: true));
      case ShipmentCompleteAction.openTracking:
        emit(state.copyWith(showTracking: !state.showTracking));
      case ShipmentCompleteAction.togglePodStatus:
        emit(state.copyWith(showPodStatus: !state.showPodStatus));
      case ShipmentCompleteAction.toggleRelatedDocuments:
        emit(state.copyWith(showRelatedDocuments: !state.showRelatedDocuments));
      case ShipmentCompleteAction.backToList:
        emit(
          state.copyWith(
            showDetail: false,
            showTracking: false,
            showPodStatus: false,
            showRelatedDocuments: false,
          ),
        );
      case ShipmentCompleteAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
      case ShipmentCompleteAction.refreshHistory:
        emit(state.copyWith(isLoading: true));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!emit.isDone) {
          emit(state.copyWith(isLoading: false));
        }
    }
  }
}
