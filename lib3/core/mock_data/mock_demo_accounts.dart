import 'package:volt/core/mock_data/mock_authentication_data.dart';
import 'package:volt/core/session/demo_user_session.dart';

/// One seeded identity in the mock identity-provider directory.
///
/// OTM accounts have a local mock username/password. VBL SSO accounts have an
/// identity ID only: the prototype deliberately does not collect a corporate
/// password because that belongs to the VBL identity provider.
class MockDemoAccount {
  const MockDemoAccount({
    required this.id,
    required this.displayName,
    required this.username,
    required this.password,
    required this.roles,
    required this.authenticationMethod,
  });

  final String id;
  final String displayName;
  final String username;
  final String password;
  final List<DemoRole> roles;
  final String authenticationMethod;

  DemoAuthenticatedUser toAuthenticatedUser() => DemoAuthenticatedUser(
        id: id,
        displayName: displayName,
        loginId: username,
        roles: roles,
        authenticationMethod: authenticationMethod,
      );
}

class MockDemoAccounts {
  MockDemoAccounts._();

  static const MockDemoAccount driver = MockDemoAccount(
    id: 'driver-rakesh',
    displayName: 'Rakesh Kumar',
    username: MockAuthenticationData.driverMobileNumber,
    password: '',
    roles: <DemoRole>[DemoRole.driver],
    authenticationMethod: 'Driver mobile number + OTP',
  );

  static const List<MockDemoAccount> otmAccounts = <MockDemoAccount>[
    MockDemoAccount(
      id: 'otm-transporter',
      displayName: 'Rakesh Kumar',
      username: 'northline.transport',
      password: 'VOLTdemo123',
      roles: <DemoRole>[DemoRole.transporter],
      authenticationMethod: 'OTM username and password',
    ),
    MockDemoAccount(
      id: 'otm-distributor',
      displayName: 'Amit Sharma',
      username: 'jaipur.distributor',
      password: 'VOLTdemo123',
      roles: <DemoRole>[DemoRole.distributor],
      authenticationMethod: 'OTM username and password',
    ),
    MockDemoAccount(
      id: 'otm-security-guard',
      displayName: 'Greater Noida Security Desk',
      username: 'gno.guard',
      password: 'GateDemo123',
      roles: <DemoRole>[DemoRole.securityGuard],
      authenticationMethod: 'Shared plant username and password',
    ),
    MockDemoAccount(
      id: 'otm-checker',
      displayName: 'Suresh Yadav',
      username: 'gno.checker',
      password: 'VOLTdemo123',
      roles: <DemoRole>[DemoRole.checker],
      authenticationMethod: 'OTM username and password',
    ),
  ];

  static const List<MockDemoAccount> vblAccounts = <MockDemoAccount>[
    MockDemoAccount(
      id: 'vbl-shipping-store',
      displayName: 'Shipping / Store',
      username: 'shipping.store@vbl.demo',
      password: '',
      roles: <DemoRole>[DemoRole.shippingStore],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
    MockDemoAccount(
      id: 'vbl-planner',
      displayName: 'Transportation Planner',
      username: 'planner@vbl.demo',
      password: '',
      roles: <DemoRole>[DemoRole.transportationPlanner],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
    MockDemoAccount(
      id: 'vbl-finance',
      displayName: 'VBL Finance',
      username: 'finance@vbl.demo',
      password: '',
      roles: <DemoRole>[DemoRole.vblFinance],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
    MockDemoAccount(
      id: 'vbl-otm-approver',
      displayName: 'VBL / RJ Corp OTM Approver',
      username: 'otm.approver@vbl.demo',
      password: '',
      roles: <DemoRole>[DemoRole.otmApprover],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
    MockDemoAccount(
      id: 'vbl-business-user',
      displayName: 'Authorised VBL Business User',
      username: 'business.user@vbl.demo',
      password: '',
      roles: <DemoRole>[DemoRole.vblBusinessUser],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
    MockDemoAccount(
      id: 'vbl-shipping-planner',
      displayName: 'Shipping / Store + Transportation Planner',
      username: 'multi.role@vbl.demo',
      password: '',
      roles: <DemoRole>[
        DemoRole.shippingStore,
        DemoRole.transportationPlanner,
      ],
      authenticationMethod: 'Mock VBL SSO identity',
    ),
  ];

  static MockDemoAccount? findOtm(String username) {
    final String normalized = username.trim().toLowerCase();
    for (final MockDemoAccount account in otmAccounts) {
      if (account.username == normalized) return account;
    }
    return null;
  }

  static MockDemoAccount? findVbl(String username) {
    final String normalized = username.trim().toLowerCase();
    for (final MockDemoAccount account in vblAccounts) {
      if (account.username == normalized) return account;
    }
    return null;
  }
}
