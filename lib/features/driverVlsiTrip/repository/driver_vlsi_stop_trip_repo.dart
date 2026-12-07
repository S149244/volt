class DriverVlsiStopTripRepo {
  bool canConfirmFinalStop({
    required String odometer,
    required bool photoCaptured,
  }) {
    final reading = int.tryParse(odometer.replaceAll(',', '').trim());
    return reading != null && reading >= 0 && photoCaptured;
  }

  Future<bool> validateFinalStopPrerequisites() async => true;

  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    return 'VISI-100247 Greater Noida Jaipur Ajmer '
            'HR 55 AB 1234 Rakesh Kumar first drop Gate-In'
        .toLowerCase()
        .contains(query.toLowerCase());
  }
}
