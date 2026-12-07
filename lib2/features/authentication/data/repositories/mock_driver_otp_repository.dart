import 'package:volt/features/authentication/domain/repositories/driver_otp_repository.dart';
import 'package:volt/core/mock_data/mock_authentication_data.dart';

/// Deterministic S-05 demo repository. Replace with the approved
/// middleware-backed Driver identity adapter before production use.
class MockDriverOtpRepository implements DriverOtpRepository {
  const MockDriverOtpRepository({
    this.responseDelay = const Duration(milliseconds: 700),
  });

  static const String demoMobileNumber = MockAuthenticationData.driverMobileNumber;
  static const String demoOtp = MockAuthenticationData.driverSuccessfulOtp;
  static const String expiredDemoOtp = MockAuthenticationData.driverExpiredOtp;

  final Duration responseDelay;

  @override
  Future<DriverOtpSendResult> sendOtp({
    required String mobileNumber,
  }) async {
    await Future<void>.delayed(responseDelay);
    if (mobileNumber == demoMobileNumber) {
      return const DriverOtpSendResult(
        outcome: DriverOtpSendOutcome.sent,
        canResend: true,
      );
    }
    return const DriverOtpSendResult(
      outcome: DriverOtpSendOutcome.failed,
    );
  }

  @override
  Future<DriverOtpVerifyOutcome> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    await Future<void>.delayed(responseDelay);

    if (mobileNumber == demoMobileNumber && otp == expiredDemoOtp) {
      return DriverOtpVerifyOutcome.expired;
    }
    if (mobileNumber == demoMobileNumber && otp == demoOtp) {
      return DriverOtpVerifyOutcome.verified;
    }
    return DriverOtpVerifyOutcome.invalid;
  }
}
