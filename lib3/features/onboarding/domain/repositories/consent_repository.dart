import '../entities/location_consent_record.dart';

/// Persistence boundary for the local demo consent receipts.
/// Replace this implementation with middleware-backed persistence when the
/// approved consent API is available. The local receipt is not the production
/// legal audit record.
abstract class ConsentRepository {
  Future<LocationConsentRecord?> readLocationConsent();

  Future<void> saveLocationConsent({
    required bool accepted,
    required DateTime recordedAt,
    bool permissionRequestStarted = false,
  });

  Future<bool> hasPrivacyAcknowledgement({required String policyVersion});

  Future<bool> submitPrivacyAcknowledgement({
    required DateTime acknowledgedAt,
    required String policyVersion,
  });
}
