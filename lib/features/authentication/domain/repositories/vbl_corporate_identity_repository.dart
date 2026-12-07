/// Outcome returned by the corporate identity provider hand-off.
enum VblCorporateIdentityOutcome {
  verified,
  failed,
}

/// Boundary for the approved VBL corporate identity integration.
///
/// The production implementation will launch the configured corporate SSO
/// hand-off and return only its verified/failed outcome. VOLT must not collect
/// or store the corporate password on this screen.
abstract class VblCorporateIdentityRepository {
  Future<VblCorporateIdentityOutcome> beginCorporateSignIn();
}
