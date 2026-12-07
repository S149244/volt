import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_bloc.dart';
import 'package:volt/features/assignedApproval/presentation/bloc/assigned_approval_state.dart';
import 'package:volt/features/assignedApproval/presentation/screens/assigned_approval_screens.dart';
import 'package:volt/features/assignedApproval/repository/assigned_approval_repo.dart';

void main() {
  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('approver submits a reasoned decision and sees acknowledgement', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = AssignedApprovalBloc(repository: AssignedApprovalRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: AssignedApprovalScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Assigned approvals'), findsOneWidget);
    expect(find.text('Only your assigned decisions'), findsOneWidget);
    expect(find.text('MOB-049 gate / dock deviation'), findsOneWidget);

    await tester.tap(find.text('View assigned request'));
    await tester.pumpAndSettle();
    expect(find.text('Approver comments / reason'), findsOneWidget);

    await tester.tap(find.text('Approve request'));
    await tester.pumpAndSettle();
    expect(bloc.state.showReasonError, isTrue);
    expect(bloc.state.canChooseDecision, isFalse);

    await tester.enterText(
      find.byKey(const ValueKey('assigned-approval-reason')),
      'Source record reviewed',
    );
    await tester.pumpAndSettle();
    expect(bloc.state.canChooseDecision, isTrue);

    await tester.tap(find.text('Approve request').first);
    await tester.pumpAndSettle();
    expect(find.text('Approve this assigned deviation?'), findsOneWidget);
    await tester.tap(find.text('Approve request').last);
    await tester.pumpAndSettle();
    expect(
      bloc.state.decisionStatus,
      AssignedDecisionStatus.awaitingAcknowledgement,
    );
    expect(find.text('Decision awaiting acknowledgement'), findsOneWidget);

    await tester.tap(find.text('Refresh status'));
    await tester.pumpAndSettle();
    expect(bloc.state.decisionStatus, AssignedDecisionStatus.acknowledged);
    expect(find.text('Decision acknowledged'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('No assigned approvals'), findsOneWidget);
    await tester.tap(find.text('Refresh inbox'));
    await tester.pumpAndSettle();
    expect(
      find.text('Only assigned approval requests appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('evidence action clearly reports unavailable attachment', (
    tester,
  ) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AssignedApprovalBloc(repository: AssignedApprovalRepo()),
        child: const MaterialApp(home: AssignedApprovalScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('View assigned request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View evidence'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'No source attachment is linked to this demo request.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Approver comments / reason'), findsOneWidget);
  });

  testWidgets('reject action requires explicit confirmation', (tester) async {
    setMobileViewport(tester);
    final bloc = AssignedApprovalBloc(repository: AssignedApprovalRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: AssignedApprovalScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('View assigned request'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('assigned-approval-reason')),
      'Source record does not support this deviation',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reject request'));
    await tester.pumpAndSettle();

    expect(find.text('Reject this assigned deviation?'), findsOneWidget);
    await tester.tap(find.text('Reject request').last);
    await tester.pumpAndSettle();
    expect(
      bloc.state.decisionStatus,
      AssignedDecisionStatus.awaitingAcknowledgement,
    );
  });

  testWidgets('source status is read-only and can be refreshed', (
    tester,
  ) async {
    setMobileViewport(tester);
    final bloc = AssignedApprovalBloc(repository: AssignedApprovalRepo());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: AssignedApprovalScreens()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('View source status'));
    await tester.pumpAndSettle();
    expect(find.text('Quantity mismatch / source status'), findsOneWidget);
    expect(
      find.text('Shipping correction pending · Read-only status'),
      findsOneWidget,
    );
    await tester.tap(find.text('Refresh source status'));
    await tester.pumpAndSettle();
    expect(
      find.text('Shipping correction pending · Read-only status'),
      findsOneWidget,
    );
  });

  testWidgets('empty assigned inbox offers refresh', (tester) async {
    setMobileViewport(tester);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AssignedApprovalBloc(
          repository: AssignedApprovalRepo(),
          initialState: const AssignedApprovalState(hasAssignedRequest: false),
        ),
        child: const MaterialApp(home: AssignedApprovalScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No assigned approvals'), findsOneWidget);
    expect(find.text('Refresh inbox'), findsOneWidget);
    expect(find.text('View assigned request'), findsNothing);
  });
}
