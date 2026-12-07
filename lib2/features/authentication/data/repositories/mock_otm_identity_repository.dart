import 'package:volt/core/mock_data/mock_authentication_data.dart';
import 'package:volt/core/mock_data/mock_demo_accounts.dart';
import 'package:volt/features/authentication/domain/repositories/otm_identity_repository.dart';

/// Deterministic demo repository. Replace with the middleware-backed OTM
/// identity repository when the approved authentication contract is available.
class MockOtmIdentityRepository implements OtmIdentityRepository {
  const MockOtmIdentityRepository({
    this.responseDelay = const Duration(milliseconds: 1100),
  });

  static const String demoUsername = MockAuthenticationData.otmUsername;
  static const String demoPassword = MockAuthenticationData.otmPassword;

  final Duration responseDelay;

  @override
  Future<OtmIdentityOutcome> authenticate({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(responseDelay);

    final String normalizedUsername = username.trim().toLowerCase();

    if (normalizedUsername == MockAuthenticationData.otmLockedUsername) {
      return OtmIdentityOutcome.accountLocked;
    }
    if (normalizedUsername == MockAuthenticationData.otmInactiveUsername) {
      return OtmIdentityOutcome.accountInactive;
    }
    if (normalizedUsername == MockAuthenticationData.otmNetworkFailureUsername) {
      return OtmIdentityOutcome.networkFailed;
    }
    final MockDemoAccount? account = MockDemoAccounts.findOtm(normalizedUsername);
    if (account != null && password == account.password) {
      return OtmIdentityOutcome.authenticated;
    }

    return OtmIdentityOutcome.invalidCredentials;
  }
}
