import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/authentication/domain/entities/sign_in_method.dart';
import 'package:volt/features/authentication/presentation/bloc/sign_in_method_bloc.dart';
import 'package:volt/features/authentication/presentation/screens/sign_in_method_screen.dart';

void main() {
  Future<void> pumpSignInScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => SignInMethodBloc(),
          child: const SignInMethodScreen(),
        ),
      ),
    );
  }

  testWidgets('S-02 starts with no method selected and Continue disabled',
      (tester) async {
    await pumpSignInScreen(tester);

    final continueButton = tester.widget<InkWell>(
      find.byKey(const ValueKey<String>('s02_continue_button')),
    );

    expect(find.text('Welcome to VOLT'), findsOneWidget);
    expect(find.text('VBL SSO'), findsOneWidget);
    expect(find.text('Username and Password'), findsOneWidget);
    expect(find.text('Mobile number and OTP'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(continueButton.onTap, isNull);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('selecting a method enables Continue and removes the lock',
      (tester) async {
    await pumpSignInScreen(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('s02_option_vblSso')),
    );
    await tester.pumpAndSettle();

    final continueButton = tester.widget<InkWell>(
      find.byKey(const ValueKey<String>('s02_continue_button')),
    );
    final selectedOption = tester.widget<Semantics>(
      find.byKey(
        const ValueKey<String>('s02_option_semantics_vblSso'),
      ),
    );

    expect(continueButton.onTap, isNotNull);
    expect(selectedOption.properties.selected, isTrue);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('all three authentication methods can be selected',
      (tester) async {
    await pumpSignInScreen(tester);

    for (final method in SignInMethod.values) {
      await tester.tap(
        find.byKey(ValueKey<String>('s02_option_${method.name}')),
      );
      await tester.pumpAndSettle();

      final selectedOption = tester.widget<Semantics>(
        find.byKey(
          ValueKey<String>('s02_option_semantics_${method.name}'),
        ),
      );
      expect(selectedOption.properties.selected, isTrue);

      for (final otherMethod in SignInMethod.values.where(
        (candidate) => candidate != method,
      )) {
        final otherOption = tester.widget<Semantics>(
          find.byKey(
            ValueKey<String>('s02_option_semantics_${otherMethod.name}'),
          ),
        );
        expect(otherOption.properties.selected, isFalse);
      }
    }
  });
}
