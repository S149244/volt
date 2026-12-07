/// Operational roles exposed by the S-11 prototype dashboards.
///
/// The role list on a demo user represents the roles returned by the mocked
/// identity provider. Users may select only one of those assigned roles.
enum DemoRole {
  driver('driver', 'Driver', 'Northline Logistics'),
  transporter('transporter', 'Transporter / Coordinator', 'Northline Logistics'),
  distributor('distributor', 'Distributor', 'Jaipur Hub'),
  securityGuard('security-guard', 'Security Guard', 'Greater Noida'),
  checker('checker', 'Checker', 'Greater Noida'),
  shippingStore('shipping-store', 'Shipping / Store', 'Greater Noida'),
  transportationPlanner('transportation-planner', 'Transportation Planner', 'Greater Noida'),
  vblFinance('vbl-finance', 'VBL Finance', 'Greater Noida'),
  otmApprover('otm-approver', 'VBL / RJ Corp OTM Approver', 'Greater Noida'),
  vblBusinessUser('vbl-business-user', 'Authorised VBL Business User', 'Greater Noida');

  const DemoRole(this.id, this.displayName, this.scopeLabel);

  final String id;
  final String displayName;
  final String scopeLabel;

  String get homeTitle => switch (this) {
        DemoRole.transporter => 'Transporter',
        DemoRole.vblBusinessUser => 'Shipment visibility',
        _ => displayName,
      };
}

class DemoAuthenticatedUser {
  const DemoAuthenticatedUser({
    required this.id,
    required this.displayName,
    required this.loginId,
    required this.roles,
    required this.authenticationMethod,
  });

  final String id;
  final String displayName;
  final String loginId;
  final List<DemoRole> roles;
  final String authenticationMethod;
}

/// In-memory session store for this mock-functional prototype only.
///
/// Production must replace this with the authenticated session and role claims
/// returned by the approved identity/middleware contract.
class DemoUserSession {
  DemoUserSession._();

  static final DemoUserSession instance = DemoUserSession._();

  DemoAuthenticatedUser? _user;
  DemoRole? _activeRole;
  Map<String, String> _permissionResults = const <String, String>{};

  DemoAuthenticatedUser? get user => _user;
  DemoRole? get activeRole => _activeRole;
  Map<String, String> get permissionResults => _permissionResults;

  void signIn(DemoAuthenticatedUser user) {
    if (user.roles.isEmpty) {
      throw ArgumentError.value(user.roles, 'roles', 'At least one role is required.');
    }
    _user = user;
    _activeRole = user.roles.length == 1 ? user.roles.first : null;
    _permissionResults = const <String, String>{};
  }

  bool selectRole(DemoRole role) {
    final DemoAuthenticatedUser? current = _user;
    if (current == null || !current.roles.contains(role)) return false;
    _activeRole = role;
    return true;
  }

  void updatePermissionResults(Map<String, String> results) {
    _permissionResults = Map<String, String>.unmodifiable(results);
  }

  void signOut() {
    _user = null;
    _activeRole = null;
    _permissionResults = const <String, String>{};
  }
}
