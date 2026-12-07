class DistributorGateInRepo {
  Future<String> getGateInPin(String shipmentId) async {
    if (shipmentId == 'SHP-100245') return '482916';
    return '482916';
  }

  Future<String> getGateOutPin(String shipmentId) async {
    if (shipmentId == 'SHP-100245') return '735284';
    return '735284';
  }

  Future<bool> shareApplicablePin({
    required String shipmentId,
    required String pin,
  }) async {
    return shipmentId.isNotEmpty && pin.isNotEmpty;
  }
}
