import 'package:volt/features/authentication/domain/repositories/vbl_corporate_identity_repository.dart';

/// Deterministic mock used until the VBL identity endpoint is configured.
class MockVblCorporateIdentityRepository
    implements VblCorporateIdentityRepository {
  const MockVblCorporateIdentityRepository({
    this.shouldFail = false,
    this.responseDelay = const Duration(milliseconds: 1400),
  });

  final bool shouldFail;
  final Duration responseDelay;

  @override
  Future<VblCorporateIdentityOutcome> beginCorporateSignIn() async {
    await Future<void>.delayed(responseDelay);
    return shouldFail
        ? VblCorporateIdentityOutcome.failed
        : VblCorporateIdentityOutcome.verified;
  }
}
