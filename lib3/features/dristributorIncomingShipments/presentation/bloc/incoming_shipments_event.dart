import 'package:equatable/equatable.dart';

class IncomingShipmentsEvent extends Equatable {
  const IncomingShipmentsEvent();

  @override
  List<Object?> get props => [];
}

class LoadIncomingShipments extends IncomingShipmentsEvent {
  const LoadIncomingShipments();
}

class SearchIncomingShipments extends IncomingShipmentsEvent {
  const SearchIncomingShipments(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class ToggleIncomingShipmentSearch extends IncomingShipmentsEvent {
  const ToggleIncomingShipmentSearch(this.showSearch);

  final bool showSearch;

  @override
  List<Object?> get props => [showSearch];
}

class OpenIncomingShipment extends IncomingShipmentsEvent {
  const OpenIncomingShipment(this.shipmentId);

  final String shipmentId;

  @override
  List<Object?> get props => [shipmentId];
}

class CloseIncomingShipment extends IncomingShipmentsEvent {
  const CloseIncomingShipment();
}
