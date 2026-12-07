class IncomingShipment {
  const IncomingShipment({
    required this.shipmentId,
    required this.plant,
    required this.vehicle,
    required this.driver,
    required this.transporter,
    required this.cases,
    required this.eta,
    required this.status,
    required this.actionLabel,
    this.deliveredAt,
  });

  final String shipmentId;
  final String plant;
  final String vehicle;
  final String driver;
  final String transporter;
  final String cases;
  final String eta;
  final String status;
  final String actionLabel;
  final String? deliveredAt;

  bool get isDelivered => deliveredAt != null;
}

class IncomingShipmentsRepo {
  Future<List<IncomingShipment>> getIncomingShipments() async {
    return const [
      IncomingShipment(
        shipmentId: 'SHP-100245',
        plant: 'Greater Noida Plant',
        vehicle: 'HR 55 AB 1234',
        driver: 'Rakesh Kumar',
        transporter: 'Northline Logistics',
        cases: '120 cases',
        eta: 'ETA 13 Nov,16:00 IST',
        status: 'In transit · POD open',
        actionLabel: 'View shipment & PINs',
      ),
      IncomingShipment(
        shipmentId: 'SHP-100250',
        plant: 'Kosi Plant',
        vehicle: 'UP 85 AT 3456',
        driver: '',
        transporter: '',
        cases: '148 cases',
        eta: 'ETA 13 Nov,18:30 IST',
        status: 'Assigned · Arrival pending',
        actionLabel: 'View shipment',
      ),
      IncomingShipment(
        shipmentId: 'SHP-100244',
        plant: 'Greater Noida Plant',
        vehicle: 'RJ 14 KL 2468',
        driver: '',
        transporter: '',
        cases: '',
        eta: '',
        status: 'Delivered 12 Nov,15:30 IST · POD approved',
        actionLabel: 'View delivery history',
        deliveredAt: '12 Nov,15:30 IST',
      ),
    ];
  }
}
