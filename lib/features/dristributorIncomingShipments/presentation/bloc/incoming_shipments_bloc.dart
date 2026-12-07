import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_event.dart';
import 'package:volt/features/dristributorIncomingShipments/presentation/bloc/incoming_shipments_state.dart';
import 'package:volt/features/dristributorIncomingShipments/repository/incoming_shipments_repo.dart';

class IncomingShipmentsBloc
    extends Bloc<IncomingShipmentsEvent, IncomingShipmentsState> {
  IncomingShipmentsBloc({required this.repository})
    : super(const IncomingShipmentsState()) {
    on<LoadIncomingShipments>(_onLoad);
    on<SearchIncomingShipments>(_onSearch);
    on<ToggleIncomingShipmentSearch>(_onToggleSearch);
    on<OpenIncomingShipment>(_onOpenShipment);
    on<CloseIncomingShipment>(_onCloseShipment);
  }

  final IncomingShipmentsRepo repository;

  Future<void> _onLoad(
    LoadIncomingShipments event,
    Emitter<IncomingShipmentsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    final shipments = await repository.getIncomingShipments();
    if (emit.isDone) return;
    emit(state.copyWith(isLoading: false, shipments: shipments));
  }

  void _onSearch(
    SearchIncomingShipments event,
    Emitter<IncomingShipmentsState> emit,
  ) {
    emit(state.copyWith(query: event.query, clearMessage: true));
  }

  void _onToggleSearch(
    ToggleIncomingShipmentSearch event,
    Emitter<IncomingShipmentsState> emit,
  ) {
    emit(
      state.copyWith(
        showSearch: event.showSearch,
        query: event.showSearch ? state.query : '',
        clearMessage: true,
      ),
    );
  }

  void _onOpenShipment(
    OpenIncomingShipment event,
    Emitter<IncomingShipmentsState> emit,
  ) {
    for (final shipment in state.shipments) {
      if (shipment.shipmentId == event.shipmentId) {
        emit(
          state.copyWith(
            selectedShipment: shipment,
            message: shipment.isDelivered ? 'DELIVERY_HISTORY' : 'SHIPMENT',
          ),
        );
        return;
      }
    }
    emit(state.copyWith(message: 'SHIPMENT_NOT_FOUND'));
  }

  void _onCloseShipment(
    CloseIncomingShipment event,
    Emitter<IncomingShipmentsState> emit,
  ) {
    emit(state.copyWith(clearSelectedShipment: true, clearMessage: true));
  }
}
