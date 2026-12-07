import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/driverDestinationGateIn/destination_gate_in_screen.dart';
import 'package:volt/features/driverDestinationGateIn/presentation/bloc/destination_gate_in_bloc.dart';
import 'package:volt/features/driverDestinationGateIn/repository/destination_gate_in_repo.dart';
import 'package:volt/features/driverDestinationGateOut/destination_gate_out_screen.dart';
import 'package:volt/features/driverDestinationGateOut/presentation/bloc/destination_gate_out_bloc.dart';
import 'package:volt/features/driverDestinationGateOut/repository/destination_gate_out_repo.dart';

void main() {
  void setMobileViewport(
    WidgetTester tester, {
    double width = 390,
    double height = 844,
  }) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Gate-In PIN input is limited to four digits', (tester) async {
    setMobileViewport(tester);
    final bloc = DestinationGateInBloc(repository: DestinationGateInRepo());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: DestinationGateInScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Record arrival'), findsNothing);
    expect(find.text('Complete Gate-In'), findsOneWidget);
    final completeButton = find.ancestor(
      of: find.text('Complete Gate-In'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(completeButton).onPressed, isNull);
    expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 4);
    expect(find.text('—'), findsNWidgets(4));

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(bloc.state.pin, '1234');
    expect(tester.widget<FilledButton>(completeButton).onPressed, isNotNull);

    await tester.tap(find.text('Complete Gate-In'));
    await tester.pumpAndSettle();

    expect(bloc.state.gateInAcknowledged, isTrue);
    expect(find.text('Gate-In completed'), findsOneWidget);
  });

  testWidgets('Gate-Out sample PIN contains four digits', (tester) async {
    setMobileViewport(tester, width: 600, height: 1000);
    final bloc = DestinationGateOutBloc(repository: DestinationGateOutRepo());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: const MaterialApp(home: DestinationGateOutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('—'), findsNWidgets(4));
    await tester.ensureVisible(find.text('—').first);
    await tester.tap(find.text('—').first);
    await tester.pumpAndSettle();

    expect(bloc.state.pin, '1234');
    expect(find.text('•'), findsNWidgets(4));
    expect(find.text('Validate sample PIN'), findsOneWidget);
  });

  test('Gate-In repository accepts only four numeric digits', () async {
    final repository = DestinationGateInRepo();

    expect(await repository.validatePin('1234'), isTrue);
    expect(await repository.validatePin('123'), isFalse);
    expect(await repository.validatePin('12345'), isFalse);
    expect(await repository.validatePin('12a4'), isFalse);
  });

  test('Gate-Out repository accepts the four-digit sample PIN only', () async {
    final repository = DestinationGateOutRepo();

    expect(await repository.validateSamplePin('1234'), isTrue);
    expect(await repository.validateSamplePin('123'), isFalse);
    expect(await repository.validateSamplePin('123456'), isFalse);
  });
}
