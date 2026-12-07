import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_bloc.dart';
import 'package:volt/features/gateOut/presentation/bloc/gate_out_state.dart';
import 'package:volt/features/gateOut/presentation/screens/gate_out_screens.dart';
import 'package:volt/features/gateOut/repository/gate_out_repo.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_bloc.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_state.dart';
import 'package:volt/features/qualityMismatch/presentation/screens/quality_mismatch_screens.dart';
import 'package:volt/features/qualityMismatch/repository/quality_mismatch_repo.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('calculates physical cases and advances after a quantity match', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateOutBloc(repository: GateOutRepo()),
        child: const MaterialApp(home: GateOutScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gate-Out — pending actions'), findsOneWidget);
    expect(
      find.text('3 eligible · Gross weight, Dhan and dispatch'),
      findsOneWidget,
    );

    await tester.tap(find.text('3 eligible · Gross weight, Dhan and dispatch'));
    await tester.pumpAndSettle();
    expect(find.text('Total Physical'), findsOneWidget);
    expect(find.text('56'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Calculated, awaiting validation'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Quantity Match'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Gate-Out readiness'), findsWidgets);
    expect(find.text('Authoritative checks remain required'), findsOneWidget);
  });

  testWidgets('invalid quantities disable submission', (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateOutBloc(
          repository: GateOutRepo(),
          initialState: const GateOutState(page: GateOutPage.grossDhanCheck),
        ),
        child: const MaterialApp(home: GateOutScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('quantity-L1')), '-1');
    await tester.pumpAndSettle();
    expect(find.textContaining('Invalid draft (cases)'), findsOneWidget);
    final nextButton = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Next'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('quantity mismatch exposes the OTM authorization status', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateOutBloc(
          repository: GateOutRepo(),
          initialState: GateOutState(
            page: GateOutPage.grossDhanCheck,
            physicalQuantityDraft: const {
              'L1': '10',
              'L2': '20',
              'B1': '2',
              'B2': '20',
              'Misc': '5',
              'H1': '0',
              'H2': '0',
            },
          ),
        ),
        child: const MaterialApp(home: GateOutScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Quantity Mismatch'), findsOneWidget);
    expect(find.text('View authorisation status'), findsOneWidget);

    await tester.tap(find.text('View authorisation status'));
    await tester.pumpAndSettle();
    expect(find.text('Dismiss and recheck'), findsOneWidget);
    await tester.tap(find.text('Dismiss and recheck'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Authorisation status'));
    expect(find.text('Authorisation status'), findsOneWidget);
    expect(
      find.textContaining('VOLT cannot approve or reject it.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Refresh OTM status'));
    await tester.pumpAndSettle();
    expect(find.text('Authorisation status'), findsOneWidget);
    await tester.tap(find.text('Re-enter physical measurements'));
    await tester.pumpAndSettle();
    expect(find.text('Quantity Mismatch'), findsNothing);
  });

  testWidgets('plant configuration unavailable locks the matrix', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => GateOutBloc(
          repository: GateOutRepo(),
          initialState: const GateOutState(
            page: GateOutPage.grossDhanCheck,
            dhanCheckConfigured: false,
          ),
        ),
        child: const MaterialApp(home: GateOutScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Configuration unavailable'), findsOneWidget);
    final quantityField = find.descendant(
      of: find.byKey(const ValueKey('quantity-L1')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(quantityField).readOnly, isTrue);
    final nextButton = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Next'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('refreshes weighbridge readings and captures Gross separately', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = GateOutBloc(
      repository: GateOutRepo(),
      initialState: const GateOutState(
        page: GateOutPage.grossDhanCheck,
        tareWeight: '9000',
        grossWeight: '11000',
        weighbridgeReadingsRefreshed: false,
      ),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: GateOutScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Refresh weighbridge readings'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Refresh weighbridge readings'));
    await tester.tap(find.text('Refresh weighbridge readings'));
    await tester.pumpAndSettle();
    expect(bloc.state.tareWeight, '8420');
    expect(bloc.state.grossWeight, '10580');
    expect(bloc.state.weighbridgeReadingsRefreshed, isTrue);

    await tester.ensureVisible(
      find.text('Manual capture / update (authorised)'),
    );
    await tester.tap(find.text('Manual capture / update (authorised)'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(of: find.text('Gross'), matching: find.byType(ChoiceChip)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '10600');
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('Weighbridge discrepancy'),
        matching: find.byType(ChoiceChip),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save selected weight'));
    await tester.pumpAndSettle();

    expect(bloc.state.page, GateOutPage.grossDhanCheck);
    expect(bloc.state.tareWeight, '8420');
    expect(bloc.state.grossWeight, '10600');
    expect(bloc.state.grossReason, 'Weighbridge discrepancy');
    expect(bloc.state.weighbridgeReadingsRefreshed, isFalse);
  });

  testWidgets('Security Guard Gate-Out action opens the Gate-Out screen', (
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
          path: '/gate-out',
          builder: (context, state) => BlocProvider(
            create: (_) => GateOutBloc(repository: GateOutRepo()),
            child: const GateOutScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gate-Out'));
    await tester.pumpAndSettle();

    expect(find.text('Gate-Out — pending actions'), findsOneWidget);
    expect(find.text('Local shipment search'), findsOneWidget);
  });

  testWidgets('OTM clearance opens Gate-Out readiness', (tester) async {
    setMobileViewport(tester);
    final router = GoRouter(
      initialLocation: '/quality-mismatch',
      routes: [
        GoRoute(
          path: '/quality-mismatch',
          builder: (context, state) => BlocProvider(
            create: (_) => QualityMismatchBloc(
              repository: QualityMismatchRepo(),
              initialState: const QualityMismatchState(
                showMismatchAlert: false,
                otmDecision: OtmQuantityDecision.acknowledgedClearance,
              ),
            ),
            child: const QualityMismatchScreens(),
          ),
        ),
        GoRoute(
          path: '/gate-out',
          builder: (context, state) => BlocProvider(
            create: (_) => GateOutBloc(
              repository: GateOutRepo(),
              initialState: state.extra == GateOutPage.readiness
                  ? const GateOutState(
                      page: GateOutPage.readiness,
                      validationStatus: GateOutValidationStatus.match,
                    )
                  : const GateOutState(),
            ),
            child: const GateOutScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Gate-Out readiness'));
    await tester.pumpAndSettle();

    expect(find.text('Gate-Out readiness'), findsWidgets);
    expect(find.text('Authoritative checks remain required'), findsOneWidget);
  });
}
