import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/gateIn/presentation/bloc/gate_in_bloc.dart';
import 'package:volt/features/gateIn/presentation/screens/gate_in_screens.dart';
import 'package:volt/features/gateIn/repository/gate_in_repo.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('searches tasks and completes the Gate-In confirmation flow', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateInBloc(repository: GateInRepo()),
        child: const MaterialApp(home: GateInScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gate-In — pending actions'), findsOneWidget);
    expect(find.text('SHP-100245'), findsOneWidget);
    expect(find.text('5 eligible · Tare weight and entry'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'NO-MATCH');
    await tester.pumpAndSettle();
    expect(find.text('No local shipments match this search.'), findsOneWidget);

    final clearSearchButton = find.ancestor(
      of: find.text('X'),
      matching: find.byType(OutlinedButton),
    );
    await tester.tap(clearSearchButton);
    await tester.pumpAndSettle();
    expect(find.text('SHP-100245'), findsOneWidget);

    await tester.tap(find.text('5 eligible · Tare weight and entry'));
    await tester.pumpAndSettle();
    expect(find.text('Record Source Gate-In'), findsOneWidget);
    expect(
      find.text('Acknowledged by OTM • prerequisite already recorded'),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirm Gate-In'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Source Gate-In?'), findsOneWidget);

    await tester.tap(find.text('Confirm Gate-In').last);
    await tester.pumpAndSettle();
    expect(find.text('Refresh status'), findsOneWidget);

    await tester.tap(find.text('Refresh status'));
    await tester.pumpAndSettle();
    expect(find.text('Refresh status'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Gross saved record'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('10,580'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Per-field capture audit'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Per-field capture audit'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Source Gate-In acknowledged'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Source Gate-In acknowledged'), findsOneWidget);
  });

  testWidgets('weight updates require a positive value and a reason', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateInBloc(repository: GateInRepo()),
        child: const MaterialApp(home: GateInScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('5 eligible · Tare weight and entry'));
    await tester.pumpAndSettle();
    expect(
      find.ancestor(
        of: find.text('Tare saved record'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.text('Manual capture / update (authorised)'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.text('Manual capture / update (authorised)'),
    );
    await tester.tap(find.text('Manual capture / update (authorised)'));
    await tester.pumpAndSettle();

    expect(find.text('Weight capture / update'), findsOneWidget);
    expect(find.text('Save selected weight'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.ancestor(
              of: find.text('Save selected weight'),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextFormField), '8460');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Weighbridge discrepancy'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(
      find.ancestor(
        of: find.text('Weighbridge discrepancy'),
        matching: find.byType(ChoiceChip),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save selected weight'));
    await tester.pumpAndSettle();

    expect(find.text('Tare saved record'), findsOneWidget);
    expect(find.text('8,460'), findsWidgets);
  });

  testWidgets(
    'refreshes weighbridge readings and captures Gross independently',
    (tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => GateInBloc(repository: GateInRepo()),
          child: const MaterialApp(home: GateInScreens()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 eligible · Tare weight and entry'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Refresh weighbridge readings'));
      await tester.tap(find.text('Refresh weighbridge readings'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Authorised weighbridge readings refreshed. Manual fallback still requires a reason.',
        ),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Manual capture / update (authorised)'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Manual capture / update (authorised)'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text('Gross'),
          matching: find.byType(ChoiceChip),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '10620');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Weighbridge discrepancy'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.ancestor(
          of: find.text('Weighbridge discrepancy'),
          matching: find.byType(ChoiceChip),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save selected weight'));
      await tester.pumpAndSettle();

      expect(find.text('10,620'), findsWidgets);
      expect(find.text('8,420'), findsWidgets);
      expect(
        find.text('Authorised manual fallback · Weighbridge discrepancy'),
        findsWidgets,
      );
    },
  );

  testWidgets('Security Guard Gate-In action opens the Gate-In screen', (
    tester,
  ) async {
    setMobileViewport(tester);
    final user = DemoAuthenticatedUser(
      id: 'security-guard-test',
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
    await tester.tap(find.text('Gate-In'));
    await tester.pumpAndSettle();

    expect(find.text('Gate-In — pending actions'), findsOneWidget);
    expect(find.text('Local shipment search'), findsOneWidget);
  });
}
