import 'package:volt/features/dristributorIncomingShipments/repository/incoming_shipments_repo.dart';

class IncomingShipmentsState {
  const IncomingShipmentsState({
    this.isLoading = false,
    this.message,
    this.query = '',
    this.showSearch = false,
    this.shipments = const [],
    this.selectedShipment,
  });

  final bool isLoading;
  final String? message;
  final String query;
  final bool showSearch;
  final List<IncomingShipment> shipments;
  final IncomingShipment? selectedShipment;

  List<IncomingShipment> get filteredShipments {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return shipments;
    return shipments
        .where(
          (shipment) =>
              '${shipment.shipmentId} ${shipment.plant} ${shipment.vehicle} '
                      '${shipment.driver} ${shipment.transporter} '
                      '${shipment.cases} ${shipment.eta} ${shipment.status}'
                  .toLowerCase()
                  .contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  IncomingShipmentsState copyWith({
    bool? isLoading,
    String? message,
    bool clearMessage = false,
    String? query,
    bool? showSearch,
    List<IncomingShipment>? shipments,
    IncomingShipment? selectedShipment,
    bool clearSelectedShipment = false,
  }) {
    return IncomingShipmentsState(
      isLoading: isLoading ?? this.isLoading,
      message: clearMessage ? null : message ?? this.message,
      query: query ?? this.query,
      showSearch: showSearch ?? this.showSearch,
      shipments: shipments ?? this.shipments,
      selectedShipment: clearSelectedShipment
          ? null
          : selectedShipment ?? this.selectedShipment,
    );
  }
}
