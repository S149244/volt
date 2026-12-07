import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_event.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_state.dart';
import 'package:volt/features/shipmentTracking/repository/shipment_tracking_repo.dart';

class ShipmentTrackingBloc
    extends Bloc<ShipmentTrackingEvent, ShipmentTrackingState> {
  ShipmentTrackingBloc({required this.repository})
    : super(const ShipmentTrackingState()) {
    on<ShipmentTrackingActionEvent>(_onAction);
  }

  final ShipmentTrackingRepo repository;

  void _onAction(
    ShipmentTrackingActionEvent event,
    Emitter<ShipmentTrackingState> emit,
  ) {
    switch (event.action) {
      case ShipmentTrackingAction.selectRecord:
        final index = event.recordIndex;
        if (index != null && index >= 0 && index < 3) {
          emit(state.copyWith(selectedRecord: index));
        }
      case ShipmentTrackingAction.openShipment:
        emit(state.copyWith(showDetail: true));
      case ShipmentTrackingAction.openTracking:
        emit(state.copyWith(showTracking: !state.showTracking));
      case ShipmentTrackingAction.togglePodStatus:
        emit(state.copyWith(showPodStatus: !state.showPodStatus));
      case ShipmentTrackingAction.toggleRelatedDocuments:
        emit(state.copyWith(showRelatedDocuments: !state.showRelatedDocuments));
      case ShipmentTrackingAction.backToList:
        emit(
          state.copyWith(
            showDetail: false,
            showTracking: false,
            showPodStatus: false,
            showRelatedDocuments: false,
          ),
        );
      case ShipmentTrackingAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
