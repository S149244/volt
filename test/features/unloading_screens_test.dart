import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';
import 'package:volt/features/unloading/presentation/bloc/unloading_bloc.dart';
import 'package:volt/features/unloading/presentation/screens/unloading_screens.dart';
import 'package:volt/features/unloading/repository/unloading_repo.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('reviews an unloading and accepts the checker decision', (
    tester,
  ) async {
    setMobileViewport(tester);
    final repository = UnloadingRepo();
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => UnloadingBloc(repository: repository),
        child: const MaterialApp(home: UnloadingScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unloading Activity'), findsNWidgets(2));
    expect(find.text('Shipment 100248 · Bhiwadi Warehouse'), findsOneWidget);
    expect(find.text('Shipment 100253 · Bhiwadi Warehouse'), findsOneWidget);

    await tester.tap(find.text('Review unloading').first);
    await tester.pumpAndSettle();
    expect(find.text('Shipment 100248 · Completed'), findsOneWidget);
    expect(find.text('PEP750 · Pepsi PET 750 ml'), findsOneWidget);
    expect(find.text('Awaiting Checker decision'), findsOneWidget);

    await tester.tap(find.text('Refresh decision'));
    await tester.pumpAndSettle();
    expect(find.text('Awaiting Checker decision'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(TextFormField),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byType(TextFormField),
      'Seal and count checked',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept Unloading'));
    await tester.pumpAndSettle();

    expect(find.text('Unloading accepted'), findsOneWidget);
    expect(repository.remarksFor('100248'), 'Seal and count checked');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review unloading').first);
    await tester.pumpAndSettle();
    expect(find.text('Unloading accepted'), findsOneWidget);
  });

  testWidgets('second shipment supports the reject decision', (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => UnloadingBloc(repository: UnloadingRepo()),
        child: const MaterialApp(home: UnloadingScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review unloading').last);
    await tester.pumpAndSettle();
    expect(find.text('Shipment 100253 · Completed'), findsOneWidget);
    expect(find.text('2 damaged cases'), findsOneWidget);

    await tester.tap(find.text('Reject Unloading'));
    await tester.pumpAndSettle();
    expect(find.text('Unloading rejected'), findsOneWidget);
  });

  testWidgets('Checker home opens Unloading Activity', (tester) async {
    setMobileViewport(tester);
    final user = DemoAuthenticatedUser(
      id: 'checker-unloading-test',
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
          path: '/unloading',
          builder: (context, state) => BlocProvider(
            create: (_) => UnloadingBloc(repository: UnloadingRepo()),
            child: const UnloadingScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unloading Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Shipment 100248 · Bhiwadi Warehouse'), findsOneWidget);
  });
}
