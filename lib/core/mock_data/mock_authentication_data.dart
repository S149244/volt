/// Centralised, non-production authentication fixtures for the VOLT demo.
///
/// Keep all seeded demo identities and scenario values here so the S-04 and
/// S-05 mock repositories/BLoCs use the same source of truth. These are not
/// production credentials and must never be used against real identity APIs.
class MockAuthenticationData {
  MockAuthenticationData._();

  // S-04: OTM-managed demo identity and deterministic response scenarios.
  static const String otmUsername = 'northline.transport';
  static const String otmPassword = 'VOLTdemo123';
  static const String otmLockedUsername = 'locked.user';
  static const String otmInactiveUsername = 'inactive.user';
  static const String otmNetworkFailureUsername = 'network.user';

  // S-05: registered Driver mobile number and deterministic OTP outcomes.
  static const String driverMobileNumber = '9876541234';
  static const String driverSuccessfulOtp = '246810';
  static const String driverExpiredOtp = '000000';
}
