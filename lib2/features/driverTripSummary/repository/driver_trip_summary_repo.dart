class DriverTripSummaryRepo {
  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    return 'SHP-100245 Jaipur Hub HR 55 AB 1234 Rakesh Kumar '
            'TND-20031 Greater Noida Destination Gate-Out '
            'Trip completion Tracking POD review deadline OTM transfer '
            'Pending synchronization'
        .toLowerCase()
        .contains(query.toLowerCase());
  }
}
