class LocationConsentRecord {
  const LocationConsentRecord({
    required this.accepted,
    required this.recordedAt,
    this.permissionRequestStarted = false,
  });

  final bool accepted;
  final DateTime recordedAt;

  /// True once S-08 has initiated its one-time native permission sequence.
  /// After this is set, subsequent visits only check status or open Settings;
  /// they do not launch another OS permission request.
  final bool permissionRequestStarted;
}
