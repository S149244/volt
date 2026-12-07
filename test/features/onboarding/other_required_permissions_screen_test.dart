import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:volt/features/onboarding/presentation/screens/other_required_permissions_screen.dart';

void main() {
  testWidgets('standalone other-permissions screen is no longer rendered',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OtherRequiredPermissionsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Other Required Permissions'), findsNothing);
    expect(find.text('Microphone / Audio'), findsNothing);
    expect(find.text('Camera'), findsNothing);
  });
}
