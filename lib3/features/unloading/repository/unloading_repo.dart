import 'package:volt/features/unloading/presentation/bloc/unloading_state.dart';

class UnloadingShipment {
  const UnloadingShipment({
    required this.id,
    required this.warehouse,
    required this.truckNumber,
    required this.driverName,
    required this.completedAt,
    required this.receivedCases,
    required this.listSummary,
    this.origin,
    this.startedAt,
    this.materialCode,
    this.materialName,
    this.shippedCases,
    this.discrepancy,
    this.evidence,
  });

  final String id;
  final String warehouse;
  final String truckNumber;
  final String driverName;
  final String completedAt;
  final int receivedCases;
  final String listSummary;
  final String? origin;
  final String? startedAt;
  final String? materialCode;
  final String? materialName;
  final int? shippedCases;
  final String? discrepancy;
  final String? evidence;
}

class UnloadingRepo {
  static const shipments = <UnloadingShipment>[
    UnloadingShipment(
      id: '100248',
      warehouse: 'Bhiwadi Warehouse',
      truckNumber: 'RJ 14 KL 2468',
      driverName: 'Deepak Yadav',
      completedAt: '13 Nov,14:45 IST',
      receivedCases: 144,
      listSummary: '144 received · Review pending',
      origin: 'Greater Noida',
      startedAt: '14:10',
      materialCode: 'PEP750',
      materialName: 'Pepsi PET 750 ml',
      shippedCases: 144,
      discrepancy: 'No discrepancy',
      evidence: 'Evidence available',
    ),
    UnloadingShipment(
      id: '100253',
      warehouse: 'Bhiwadi Warehouse',
      truckNumber: 'HR 38 TY 1734',
      driverName: 'Ashok Kumar',
      completedAt: '13 Nov,14:20 IST',
      receivedCases: 96,
      listSummary: '96 received · 2 damaged cases',
      discrepancy: '2 damaged cases',
    ),
  ];

  final Map<String, UnloadingDecisionStatus> _decisions = {};
  final Map<String, String> _remarks = {};

  UnloadingShipment? shipmentById(String id) {
    for (final shipment in shipments) {
      if (shipment.id == id) return shipment;
    }
    return null;
  }

  UnloadingDecisionStatus decisionFor(String shipmentId) {
    return _decisions[shipmentId] ?? UnloadingDecisionStatus.awaitingChecker;
  }

  String? remarksFor(String shipmentId) => _remarks[shipmentId];

  Future<UnloadingDecisionStatus> refreshDecision(String shipmentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return decisionFor(shipmentId);
  }

  Future<UnloadingDecisionStatus> submitDecision({
    required String shipmentId,
    required UnloadingDecisionStatus decision,
    required String remarks,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _decisions[shipmentId] = decision;
    _remarks[shipmentId] = remarks.trim();
    return decision;
  }
}
