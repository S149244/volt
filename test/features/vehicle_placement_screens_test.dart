import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/vehiclePlacement/presentation/bloc/vehicle_placement_bloc.dart';
import 'package:volt/features/vehiclePlacement/presentation/screens/vehicle_placement_screens.dart';
import 'package:volt/features/vehiclePlacement/repository/vehicle_placement_repo.dart';

void main() {
  testWidgets('vehicle number input allows only alphanumeric characters', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => VehiclePlacementBloc(repository: VehiclePlacementRepo()),
        child: const MaterialApp(home: VehiclePlacementScreens()),
      ),
    );
    await tester.pumpAndSettle();

    final vehicleNumberField = find.byKey(const ValueKey('vehicle-number'));
    await tester.enterText(vehicleNumberField, 'HR@55#AB-1234');
    await tester.pumpAndSettle();

    final editableText = tester.widget<EditableText>(
      find.descendant(
        of: vehicleNumberField,
        matching: find.byType(EditableText),
      ),
    );
    expect(editableText.controller.text, 'HR55AB1234');
  });
}
