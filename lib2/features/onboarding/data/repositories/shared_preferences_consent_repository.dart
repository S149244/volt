import 'package:shared_preferences/shared_preferences.dart';

import 'package:volt/features/onboarding/domain/entities/location_consent_record.dart';
import 'package:volt/features/onboarding/domain/repositories/consent_repository.dart';

/// Stores demo consent receipts on the device so a restart does not silently
/// lose the user's S-08/S-09 choices. Production acknowledgement must be
/// submitted to middleware and treated as authoritative there.
class SharedPreferencesConsentRepository implements ConsentRepository {
  SharedPreferencesConsentRepository({
    SharedPreferencesAsync? preferences,
    this.simulatePrivacyAcknowledgementFailure = false,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  final bool simulatePrivacyAcknowledgementFailure;

  static const String _locationAcceptedKey = 'volt.consent.location.accepted';
  static const String _locationRecordedAtKey = 'volt.consent.location.recorded_at';
  static const String _locationPermissionRequestStartedKey =
      'volt.consent.location.permission_request_started';
  static const String _privacyAcknowledgedKey = 'volt.consent.privacy.acknowledged';
  static const String _privacyAcknowledgedAtKey = 'volt.consent.privacy.acknowledged_at';
  static const String _privacyPolicyVersionKey = 'volt.consent.privacy.policy_version';

  @override
  Future<LocationConsentRecord?> readLocationConsent() async {
    final bool? accepted = await _preferences.getBool(_locationAcceptedKey);
    final String? recordedAt = await _preferences.getString(_locationRecordedAtKey);
    if (accepted == null || recordedAt == null) return null;

    final DateTime? parsed = DateTime.tryParse(recordedAt);
    if (parsed == null) return null;
    final bool permissionRequestStarted =
        await _preferences.getBool(_locationPermissionRequestStartedKey) ?? false;
    return LocationConsentRecord(
      accepted: accepted,
      recordedAt: parsed,
      permissionRequestStarted: permissionRequestStarted,
    );
  }

  @override
  Future<void> saveLocationConsent({
    required bool accepted,
    required DateTime recordedAt,
    bool permissionRequestStarted = false,
  }) async {
    await _preferences.setBool(_locationAcceptedKey, accepted);
    await _preferences.setString(_locationRecordedAtKey, recordedAt.toIso8601String());
    await _preferences.setBool(
      _locationPermissionRequestStartedKey,
      accepted && permissionRequestStarted,
    );
  }

  @override
  Future<bool> hasPrivacyAcknowledgement({required String policyVersion}) async {
    final bool acknowledged =
        await _preferences.getBool(_privacyAcknowledgedKey) ?? false;
    final String? savedVersion =
        await _preferences.getString(_privacyPolicyVersionKey);
    return acknowledged && savedVersion == policyVersion;
  }

  @override
  Future<bool> submitPrivacyAcknowledgement({
    required DateTime acknowledgedAt,
    required String policyVersion,
  }) async {
    // The delay and optional failure are demo behaviour. Replace this method
    // with the middleware acknowledgement call and only return true after its
    // acknowledgement response is received.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (simulatePrivacyAcknowledgementFailure) return false;

    await _preferences.setBool(_privacyAcknowledgedKey, true);
    await _preferences.setString(
      _privacyAcknowledgedAtKey,
      acknowledgedAt.toIso8601String(),
    );
    await _preferences.setString(_privacyPolicyVersionKey, policyVersion);
    return true;
  }
}
