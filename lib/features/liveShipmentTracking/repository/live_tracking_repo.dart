class LiveTrackingUpdate {
  const LiveTrackingUpdate({
    required this.lastUpdated,
    required this.nextUpdate,
  });

  final String lastUpdated;
  final String nextUpdate;
}

class LiveTrackingRepo {
  Future<LiveTrackingUpdate> refreshTracking() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const LiveTrackingUpdate(
      lastUpdated: '13 Nov, 13:05 IST',
      nextUpdate: '13:30 IST',
    );
  }
}
