import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_bloc.dart';
import 'package:volt/features/dockerAssignment/presentation/bloc/docker_assignment_state.dart';
import 'package:volt/features/dockerAssignment/presentation/screens/docker_assignment_screens.dart';
import 'package:volt/features/dockerAssignment/repository/docker_assignment_repo.dart';
import 'package:volt/features/home/presentation/screens/role_home_screen.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('records a dock override and refreshes arrival acknowledgement', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = DockerAssignmentBloc(repository: DockerAssignmentRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: DockerAssignmentScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review dock and record arrival'), findsOneWidget);
    expect(find.text('OTM Dock Number (original)'), findsOneWidget);
    expect(find.text('DOCK-04'), findsOneWidget);
    expect(find.text('DOCK-06'), findsOneWidget);

    await tester.tap(find.text('Record dock arrival'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm dock override'), findsOneWidget);

    final confirmButton = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Confirm override and record arrival'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(confirmButton.onPressed, isNull);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assigned dock occupied').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ElevatedButton>(
            find.ancestor(
              of: find.text('Confirm override and record arrival'),
              matching: find.byType(ElevatedButton),
            ),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Confirm override and record arrival'));
    await tester.pumpAndSettle();
    expect(find.text('Accepted final dock'), findsOneWidget);
    expect(find.text('Arrival pending acknowledgement'), findsOneWidget);
    expect(bloc.state.finalDockReadOnly, isTrue);
    expect(find.text('Refresh arrival status'), findsOneWidget);

    await tester.tap(find.text('Refresh arrival status'));
    await tester.pumpAndSettle();
    expect(find.text('Open dock-side inspection'), findsOneWidget);

    await tester.tap(find.text('Open dock-side inspection'));
    await tester.pumpAndSettle();
    expect(find.text('Dock-side inspection'), findsWidgets);
    expect(find.text('Arrival acknowledged by OTM'), findsOneWidget);
  });

  testWidgets('checker can restore the original dock before recording', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = DockerAssignmentBloc(repository: DockerAssignmentRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: DockerAssignmentScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Use original OTM dock'));
    await tester.tap(find.text('Use original OTM dock'));
    await tester.pumpAndSettle();

    expect(bloc.state.finalDockNumber, bloc.state.originalDockNumber);
    expect(find.text('OTM value retained'), findsOneWidget);
    expect(find.text('Use original OTM dock'), findsOneWidget);
    await tester.tap(find.text('Record dock arrival'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm dock override'), findsNothing);
    expect(find.text('Read-only\nOTM value retained'), findsOneWidget);
  });

  testWidgets('dock editor commits changes and restores them on cancel', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = DockerAssignmentBloc(repository: DockerAssignmentRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: DockerAssignmentScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter the final dock number, then tap Done.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), 'DOCK-08');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(bloc.state.finalDockNumber, isEmpty);
    await tester.enterText(find.byType(TextFormField), 'DOCK-08');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(bloc.state.finalDockNumber, 'DOCK-08');
    expect(bloc.state.isEditingFinalDock, isFalse);

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'DOCK-09');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(bloc.state.finalDockNumber, 'DOCK-08');
    expect(bloc.state.isEditingFinalDock, isFalse);
  });

  testWidgets('missing original assignment permits manual dock entry', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => DockerAssignmentBloc(
          repository: DockerAssignmentRepo(),
          initialState: const DockerAssignmentState(
            dockAssignmentAvailable: false,
            finalDockNumber: '',
          ),
        ),
        child: const MaterialApp(home: DockerAssignmentScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Not provided'), findsOneWidget);
    expect(find.text('Manually entered by Checker'), findsOneWidget);

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'DOCK-06');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record dock arrival'));
    await tester.pumpAndSettle();

    expect(find.text('Refresh arrival status'), findsOneWidget);
    expect(find.text('Confirm dock override'), findsNothing);
  });

  testWidgets('Checker home opens Dock assignment', (tester) async {
    setMobileViewport(tester);
    final user = DemoAuthenticatedUser(
      id: 'checker-dock-assignment-test',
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
          path: '/docker-assignment',
          builder: (context, state) => BlocProvider(
            create: (_) =>
                DockerAssignmentBloc(repository: DockerAssignmentRepo()),
            child: const DockerAssignmentScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dock Arrival & Inspection'));
    await tester.pumpAndSettle();

    expect(find.text('Review dock and record arrival'), findsOneWidget);
    expect(find.text('Checker · Greater Noida'), findsOneWidget);
  });
}
