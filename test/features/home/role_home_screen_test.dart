import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/core/mock_data/mock_demo_accounts.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/authentication/data/repositories/mock_otm_identity_repository.dart';
import 'package:volt/features/authentication/domain/repositories/otm_identity_repository.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('S-11 role-specific home dashboards', () {
    final Map<DemoRole, String> dashboardMarkers = <DemoRole, String>{
      DemoRole.driver: 'Your workload',
      DemoRole.transporter: 'Open indents',
      DemoRole.distributor: 'Expected deliveries',
      DemoRole.securityGuard: 'Choose your duty',
      DemoRole.checker: 'Your assigned activities',
      DemoRole.shippingStore: 'Dispatch actions pending',
      DemoRole.transportationPlanner: 'Assigned transit alerts',
      DemoRole.vblFinance: 'Invoices awaiting review',
      DemoRole.otmApprover: 'Approval requests pending',
      DemoRole.vblBusinessUser: 'No assigned actions',
    };

    for (final MapEntry<DemoRole, String> entry in dashboardMarkers.entries) {
      testWidgets('renders ${entry.key.displayName} home', (tester) async {
        final DemoAuthenticatedUser user = DemoAuthenticatedUser(
          id: 'test-${entry.key.id}',
          displayName: 'Test user',
          loginId: 'test-${entry.key.id}',
          roles: <DemoRole>[entry.key],
          authenticationMethod: 'test fixture',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: RoleHomeScreen(user: user, role: entry.key),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(entry.value), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('driver home shows one active-trip card without a VISI card', (
      tester,
    ) async {
      final DemoAuthenticatedUser user = DemoAuthenticatedUser(
        id: 'test-driver-home',
        displayName: 'Test driver',
        loginId: 'test-driver-home',
        roles: const <DemoRole>[DemoRole.driver],
        authenticationMethod: 'test fixture',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RoleHomeScreen(user: user, role: DemoRole.driver),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active trips'), findsOneWidget);
      expect(find.text('Trips ready to start'), findsNothing);
      expect(find.text('PODs to submit'), findsOneWidget);
    });

    testWidgets('role dashboards use the S-11 v1.2 workload content', (
      tester,
    ) async {
      Future<void> pumpRole(DemoRole role) async {
        final DemoAuthenticatedUser user = DemoAuthenticatedUser(
          id: 'test-${role.id}',
          displayName: 'Test user',
          loginId: 'test-${role.id}',
          roles: <DemoRole>[role],
          authenticationMethod: 'test fixture',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: RoleHomeScreen(user: user, role: role),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpRole(DemoRole.driver);
      expect(
        find.text('Your assigned trips and PODs · Tap a count to open'),
        findsOneWidget,
      );
      expect(find.text('Assigned active trips'), findsOneWidget);
      expect(find.text('VISI trips awaiting start'), findsOneWidget);
      expect(find.text('PODs pending submission'), findsOneWidget);

      await pumpRole(DemoRole.transporter);
      expect(
        find.text('Your authorised carrier work · Tap a count to open'),
        findsOneWidget,
      );
      expect(find.text('POD reviews pending'), findsOneWidget);
      expect(find.text('Open Spot Bids'), findsOneWidget);
      expect(find.text('Accepted Indents'), findsOneWidget);
      expect(find.text('Submit POD'), findsNothing);

      await pumpRole(DemoRole.distributor);
      expect(find.text('Your workload'), findsOneWidget);
      expect(
        find.text('Jaipur Hub · Deliveries and SO POD actions'),
        findsNothing,
      );
      expect(find.text('PODs awaiting approval'), findsOneWidget);
      expect(find.text('Completed Shipments'), findsOneWidget);

      await pumpRole(DemoRole.shippingStore);
      expect(
        find.text('Greater Noida · Your permitted dispatch actions'),
        findsOneWidget,
      );
      expect(find.text('POD visibility'), findsOneWidget);
      expect(find.text('Quantity workflow stays in OTM'), findsOneWidget);
      expect(find.text('Alerts and history'), findsOneWidget);

      await pumpRole(DemoRole.transportationPlanner);
      expect(
        find.text('Assigned alerts · Planning and placement remain in OTM'),
        findsOneWidget,
      );
      expect(find.text('Completed shipments'), findsOneWidget);
      expect(find.text('Assigned tasks · Today'), findsOneWidget);

      await pumpRole(DemoRole.vblFinance);
      expect(
        find.text('Assigned Finance reviews · Approval is not payment'),
        findsOneWidget,
      );
      expect(find.text('Spot approvals pending'), findsOneWidget);
      expect(
        find.text('Invoice approval does not imply posting or settlement.'),
        findsOneWidget,
      );

      await pumpRole(DemoRole.otmApprover);
      expect(
        find.text('Only decisions assigned to you by the OTM workflow'),
        findsOneWidget,
      );
      expect(find.text('No quantity decisions here'), findsOneWidget);

      await pumpRole(DemoRole.vblBusinessUser);
      expect(find.text('Your read-only workspace'), findsOneWidget);
      expect(find.text('Discrepancy summary'), findsOneWidget);
      expect(find.text('Submit POD'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('multi-role home exposes only assigned workspaces', (
      tester,
    ) async {
      final MockDemoAccount account = MockDemoAccounts.findVbl(
        'multi.role@vbl.demo',
      )!;
      final DemoAuthenticatedUser user = account.toAuthenticatedUser();

      await tester.pumpWidget(
        MaterialApp(home: MultiRoleHomeScreen(user: user)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your authorised roles'), findsOneWidget);
      expect(find.text('Shipping / Store'), findsOneWidget);
      expect(find.text('Transportation Planner'), findsOneWidget);
      expect(find.text('VBL Finance'), findsNothing);
      expect(find.text('No role impersonation'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('resolver presents the multi-role chooser after S-09', (
      tester,
    ) async {
      final MockDemoAccount account = MockDemoAccounts.findVbl(
        'multi.role@vbl.demo',
      )!;
      DemoUserSession.instance.signIn(account.toAuthenticatedUser());

      await tester.pumpWidget(const MaterialApp(home: RoleHomeResolver()));
      await tester.pumpAndSettle();

      expect(find.text('Multiple authorised roles'), findsOneWidget);
      expect(find.text('Shipping / Store'), findsOneWidget);
      expect(find.text('Transportation Planner'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('choosing an assigned role opens that role home', (
      tester,
    ) async {
      final MockDemoAccount account = MockDemoAccounts.findVbl(
        'multi.role@vbl.demo',
      )!;
      DemoUserSession.instance.signIn(account.toAuthenticatedUser());
      final GoRouter router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const RoleHomeResolver(),
          ),
          GoRoute(
            path: '/home/:roleId',
            builder: (context, state) =>
                RoleHomeResolver(roleId: state.pathParameters['roleId']),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shipping / Store'));
      await tester.pumpAndSettle();

      expect(find.text('Your workload'), findsOneWidget);
      expect(DemoUserSession.instance.activeRole, DemoRole.shippingStore);
      expect(tester.takeException(), isNull);
    });

    testWidgets('resolver blocks a role not assigned to the current identity', (
      tester,
    ) async {
      final MockDemoAccount account = MockDemoAccounts.findVbl(
        'multi.role@vbl.demo',
      )!;
      DemoUserSession.instance.signIn(account.toAuthenticatedUser());

      await tester.pumpWidget(
        const MaterialApp(home: RoleHomeResolver(roleId: 'vbl-finance')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('This role is not assigned to your account.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('mock demo role directory', () {
    test(
      'OTM repository accepts each seeded account/password pairing',
      () async {
        const MockOtmIdentityRepository repository = MockOtmIdentityRepository(
          responseDelay: Duration.zero,
        );
        for (final MockDemoAccount account in MockDemoAccounts.otmAccounts) {
          final OtmIdentityOutcome outcome = await repository.authenticate(
            username: account.username,
            password: account.password,
          );
          expect(
            outcome,
            OtmIdentityOutcome.authenticated,
            reason: account.username,
          );
        }
      },
    );

    test('OTM identities resolve only their seeded roles', () {
      expect(MockDemoAccounts.findOtm('northline.transport')!.roles, <DemoRole>[
        DemoRole.transporter,
      ]);
      expect(MockDemoAccounts.findOtm('jaipur.distributor')!.roles, <DemoRole>[
        DemoRole.distributor,
      ]);
      expect(MockDemoAccounts.findOtm('gno.guard')!.roles, <DemoRole>[
        DemoRole.securityGuard,
      ]);
      expect(MockDemoAccounts.findOtm('gno.checker')!.roles, <DemoRole>[
        DemoRole.checker,
      ]);
    });

    test('each VBL identity resolves only its assigned home role', () {
      for (final MockDemoAccount account in MockDemoAccounts.vblAccounts) {
        expect(
          MockDemoAccounts.findVbl(account.username)?.roles,
          account.roles,
          reason: account.username,
        );
      }
      expect(MockDemoAccounts.findVbl('multi.role@vbl.demo')!.roles, <DemoRole>[
        DemoRole.shippingStore,
        DemoRole.transportationPlanner,
      ]);
      expect(MockDemoAccounts.findVbl('unknown@vbl.demo'), isNull);
    });
  });
}
