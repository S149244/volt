import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_bloc.dart';
import 'package:volt/features/gateIn/presentation/screens/gate_in_screens.dart';
import 'package:volt/features/gateIn/repository/gate_in_repo.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_bloc.dart';
import 'package:volt/features/gateReport/presentation/bloc/gate_report_state.dart';
import 'package:volt/features/gateReport/presentation/screens/gate_report_screens.dart';
import 'package:volt/features/gateReport/repository/gate_report_repo.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'reports at gate, refreshes middleware status, then opens Gate-In',
    (tester) async {
      setMobileViewport(tester);
      final router = GoRouter(
        initialLocation: '/gate-report',
        routes: [
          GoRoute(
            path: '/gate-report',
            builder: (context, state) => BlocProvider(
              create: (_) => GateReportBloc(repository: GateReportRepo()),
              child: const GateReportScreens(),
            ),
          ),
          GoRoute(
            path: '/gate-in',
            builder: (context, state) => BlocProvider(
              create: (_) => GateInBloc(repository: GateInRepo()),
              child: const GateInScreens(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('Gate Reporting — pending actions'), findsOneWidget);
      expect(
        find.text('8 waiting · Documents, then physical checks'),
        findsOneWidget,
      );

      await tester.tap(
        find.text('8 waiting · Documents, then physical checks'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Current milestone / eligibility'), findsOneWidget);
      expect(find.text('Open pre-entry checklist'), findsOneWidget);

      await tester.tap(find.text('Open pre-entry checklist'));
      await tester.pumpAndSettle();
      expect(find.text('Pre-entry checklist'), findsWidgets);

      await tester.tap(find.text('Continue to Reported At Gate'));
      await tester.pumpAndSettle();
      expect(find.text('Review before reporting'), findsOneWidget);
      expect(find.text('All mandatory checks passed'), findsNWidgets(3));

      await tester.tap(find.text('Accept and Report at Gate'));
      await tester.pumpAndSettle();
      expect(find.text('Accept and Report at Gate?'), findsOneWidget);
      await tester.tap(find.text('Accept and Report at Gate').last);
      await tester.pumpAndSettle();
      expect(find.text('Received by middleware'), findsOneWidget);

      await tester.tap(find.text('Refresh status'));
      await tester.pumpAndSettle();
      expect(find.text('Reported At Gate acknowledged'), findsOneWidget);
      expect(find.text('Open Source Gate-In'), findsOneWidget);

      await tester.tap(find.text('Open Source Gate-In'));
      await tester.pumpAndSettle();
      expect(find.text('Gate-In — pending actions'), findsOneWidget);
    },
  );

  testWidgets('shipment search can show no matches', (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateReportBloc(repository: GateReportRepo()),
        child: const MaterialApp(home: GateReportScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'NO-MATCH');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No matching shipments'), findsOneWidget);
  });

  testWidgets('authorised OTM duplicates require explicit shipment selection', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateReportBloc(
          repository: GateReportRepo(),
          initialState: const GateReportState(
            page: GateReportPage.findShipment,
            searchQuery: 'SHP-100245',
            searchStatus: GateReportSearchStatus.multipleMatches,
          ),
        ),
        child: const MaterialApp(home: GateReportScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('More than one authorised match'), findsOneWidget);
    expect(
      find.text('Select the correct shipment before opening an activity.'),
      findsOneWidget,
    );

    await tester.tap(find.text('SHP-100245').last);
    await tester.pumpAndSettle();
    expect(find.text('Open pre-entry checklist'), findsOneWidget);
  });

  testWidgets('recheck-required results disable gate reporting', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateReportBloc(
          repository: GateReportRepo(),
          initialState: const GateReportState(
            page: GateReportPage.reportedAtGate,
            checklistRequiresRecheck: true,
          ),
        ),
        child: const MaterialApp(home: GateReportScreens()),
      ),
    );
    await tester.pumpAndSettle();

    final acceptButton = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Accept and Report at Gate'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(acceptButton.onPressed, isNull);
    expect(find.text('Required result must be rechecked'), findsNWidgets(3));

    await tester.tap(find.text('Return to checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recheck and continue'));
    await tester.pumpAndSettle();
    expect(find.text('Review before reporting'), findsOneWidget);
  });

  testWidgets('Security Guard Gate Reporting action opens its workflow', (
    tester,
  ) async {
    setMobileViewport(tester);
    final user = DemoAuthenticatedUser(
      id: 'security-guard-gate-report-test',
      displayName: 'Test Guard',
      loginId: 'guard@test',
      roles: const <DemoRole>[DemoRole.securityGuard],
      authenticationMethod: 'test',
    );
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              RoleHomeScreen(user: user, role: DemoRole.securityGuard),
        ),
        GoRoute(
          path: '/gate-report',
          builder: (context, state) => BlocProvider(
            create: (_) => GateReportBloc(repository: GateReportRepo()),
            child: const GateReportScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gate Reporting'));
    await tester.pumpAndSettle();

    expect(find.text('Gate Reporting — pending actions'), findsOneWidget);
    expect(find.text('Local shipment search'), findsOneWidget);
  });
}
