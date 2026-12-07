class DriverVlsiStartTripRepo {
  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    return 'VISI-100247 Greater Noida Jaipur Ajmer '
            'HR 55 AB 1234 Rakesh Kumar'
        .toLowerCase()
        .contains(query.toLowerCase());
  }

  bool canStartTrip({required String odometer, required bool photoAttached}) {
    final reading = int.tryParse(odometer.replaceAll(',', '').trim());
    return reading != null && reading >= 0 && photoAttached;
  }

  Future<void> acknowledgeStart({
    required String odometer,
    required bool photoAttached,
  }) async {
    if (!canStartTrip(odometer: odometer, photoAttached: photoAttached)) {
      throw ArgumentError('A valid odometer reading and photo are required.');
    }
  }
}
