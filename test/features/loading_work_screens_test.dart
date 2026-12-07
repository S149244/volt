import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';
import 'package:volt/features/loadingWork/presentation/bloc/loading_work_bloc.dart';
import 'package:volt/features/loadingWork/presentation/screens/loading_work_screens.dart';
import 'package:volt/features/loadingWork/repository/loading_work_repo.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'acknowledges Loading Start, validates a variance, and completes loading',
    (tester) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => LoadingWorkBloc(repository: LoadingWorkRepo()),
          child: const MaterialApp(home: LoadingWorkScreens()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Record the loading activity'), findsOneWidget);
      expect(find.text('Loading Start not yet acknowledged'), findsOneWidget);
      expect(
        find.text(
          'Loading completion is blocked until Loading Start is accepted.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Loading Start').first);
      await tester.pumpAndSettle();
      expect(find.text('Record Loading Start?'), findsOneWidget);
      await tester.tap(find.text('Loading Start').last);
      await tester.pumpAndSettle();
      expect(find.text('Loading Start is pending'), findsWidgets);

      await tester.tap(find.text('Refresh status'));
      await tester.pumpAndSettle();
      expect(find.text('Review materials / batches'), findsOneWidget);

      await tester.tap(find.text('Review materials / batches'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review PEP750 · PEP131126-A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit selected line'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('-1 case'));
      await tester.pumpAndSettle();
      final validateButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Validate and save line'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(validateButton.onPressed, isNull);

      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Damaged cases not loaded').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Validate and save line'));
      await tester.pumpAndSettle();
      expect(find.text('Configured OTM decision pending'), findsOneWidget);

      await tester.tap(find.text('Refresh OTM validation'));
      await tester.pumpAndSettle();
      expect(find.text('Returned OTM decision'), findsOneWidget);

      await tester.tap(find.text('Correct rejected line'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+1 case'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Validate and save line'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refresh OTM validation'));
      await tester.pumpAndSettle();
      expect(find.text('OTM quantity validation accepted'), findsOneWidget);

      await tester.tap(find.text('Review and complete loading'));
      await tester.pumpAndSettle();
      expect(
        find.text('Confirm loading is physically finished'),
        findsOneWidget,
      );
      await tester.tap(find.text('Confirm Loading Completed'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Loading Completed is pending'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Loading Completed is pending'), findsOneWidget);

      await tester.tap(find.text('Refresh status'));
      await tester.pumpAndSettle();
      expect(find.text('Loading Completed acknowledged'), findsOneWidget);
    },
  );

  testWidgets('loading worklist preserves access to a second shipment', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => LoadingWorkBloc(repository: LoadingWorkRepo()),
        child: const MaterialApp(home: LoadingWorkScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Loading worklist - keep draft'));
    await tester.pumpAndSettle();
    expect(find.text('SHP-100246 · Dock 02'), findsOneWidget);
    expect(find.text('Continue loading'), findsOneWidget);

    await tester.tap(find.text('Continue loading'));
    await tester.pumpAndSettle();
    expect(find.text('SHP-100246'), findsOneWidget);
    expect(
      find.textContaining('Final dock: DOCK-02 · Greater Noida Plant'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('Planned 96 · Actual 96'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Planned 96 · Actual 96'), findsOneWidget);
  });

  testWidgets('Checker home opens Loading Work', (tester) async {
    setMobileViewport(tester);
    final user = DemoAuthenticatedUser(
      id: 'checker-loading-work-test',
      displayName: 'Test Checker',
      loginId: 'checker@test',
      roles: const <DemoRole>[DemoRole.checker],
      authenticationMethod: 'test',
    );
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              RoleHomeScreen(user: user, role: DemoRole.checker),
        ),
        GoRoute(
          path: '/loading-work',
          builder: (context, state) => BlocProvider(
            create: (_) => LoadingWorkBloc(repository: LoadingWorkRepo()),
            child: const LoadingWorkScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loading Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Record the loading activity'), findsOneWidget);
    expect(find.text('Checker • Greater Noida'), findsOneWidget);
  });
}
