enum DriverOtpSendOutcome {
  sent,
  failed,
}

class DriverOtpSendResult {
  const DriverOtpSendResult({
    required this.outcome,
    this.canResend = false,
  });

  final DriverOtpSendOutcome outcome;

  /// Comes from the identity service. The Driver client must not invent its
  /// own resend window or bypass server-side OTP sending limits.
  final bool canResend;
}

enum DriverOtpVerifyOutcome {
  verified,
  invalid,
  expired,
}

/// Contract for the Driver's registered-mobile-number OTP route.
///
/// Production implementation must call the approved middleware/identity
/// endpoint and use its resend availability/expiry responses. This contract
/// deliberately does not create an application session before verification.
abstract class DriverOtpRepository {
  Future<DriverOtpSendResult> sendOtp({required String mobileNumber});

  Future<DriverOtpVerifyOutcome> verifyOtp({
    required String mobileNumber,
    required String otp,
  });
}
