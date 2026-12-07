import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_bloc.dart';
import 'package:volt/features/qualityMismatch/presentation/bloc/quality_mismatch_state.dart';
import 'package:volt/features/qualityMismatch/presentation/screens/quality_mismatch_screens.dart';
import 'package:volt/features/qualityMismatch/repository/quality_mismatch_repo.dart';

void main() {
  testWidgets('reviews mismatch and accepts re-entered physical quantity', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => QualityMismatchBloc(repository: QualityMismatchRepo()),
        child: const MaterialApp(home: QualityMismatchScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quantity mismatch'), findsOneWidget);
    expect(find.text('Review the physical result'), findsOneWidget);
    expect(find.text('Dismiss and recheck'), findsOneWidget);

    await tester.tap(find.text('Dismiss and recheck'));
    await tester.pumpAndSettle();
    expect(find.text('Physical quantity: 117 cases'), findsOneWidget);
    expect(
      find.text('Shipping review pending · Recheck measurements'),
      findsOneWidget,
    );

    await tester.tap(find.text('Re-enter physical measurements'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '121');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Physical quantity: 121 cases'), findsOneWidget);
    expect(find.text('Decision remains in OTM'), findsOneWidget);
    expect(find.text('Refresh OTM status'), findsOneWidget);
  });

  testWidgets(
    'renders OTM pending, clearance, rejection and unavailable states',
    (tester) async {
      const cases = <(OtmQuantityDecision, String)>[
        (OtmQuantityDecision.reviewPending, 'Shipping review pending'),
        (OtmQuantityDecision.acknowledgedClearance, 'Acknowledged clearance'),
        (OtmQuantityDecision.rejected, 'Rejected — read-only'),
        (OtmQuantityDecision.unavailable, 'Status not available'),
      ];

      for (final (decision, expectedLabel) in cases) {
        await tester.pumpWidget(
          BlocProvider(
            key: ValueKey(decision),
            create: (_) => QualityMismatchBloc(
              repository: QualityMismatchRepo(),
              initialState: QualityMismatchState(
                showMismatchAlert: false,
                otmDecision: decision,
              ),
            ),
            child: const MaterialApp(home: QualityMismatchScreens()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining(expectedLabel), findsOneWidget);
        expect(
          find.text('Open Gate-Out readiness'),
          decision == OtmQuantityDecision.acknowledgedClearance
              ? findsOneWidget
              : findsNothing,
        );
      }
    },
  );
}
