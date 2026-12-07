import 'package:url_launcher/url_launcher.dart';

/// Opens the platform phone dialler with a number pre-filled.
///
/// This deliberately uses a `tel:` URI rather than direct-call APIs. Android
/// and iOS do not require VOLT to request phone-state or call permissions for
/// this user-initiated dialler hand-off; the user reviews and starts the call
/// in the native phone application.
class PhoneDialer {
  const PhoneDialer._();

  static Future<bool> open(String phoneNumber) async {
    final String normalized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final String digits = normalized.replaceAll('+', '');
    if (digits.isEmpty || normalized.indexOf('+') > 0 ||
        '+'.allMatches(normalized).length > 1) {
      return false;
    }

    final Uri uri = Uri(scheme: 'tel', path: normalized);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
