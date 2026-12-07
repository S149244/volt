enum OtmIdentityOutcome {
  authenticated,
  invalidCredentials,
  accountLocked,
  accountInactive,
  networkFailed,
}

abstract class OtmIdentityRepository {
  Future<OtmIdentityOutcome> authenticate({
    required String username,
    required String password,
  });
}
