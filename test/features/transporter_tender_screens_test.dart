import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/bloc/transporter_tender_bloc.dart';
import 'package:volt/features/tenderDetailTransporter/presentation/screens/transporter_tender_screens.dart';
import 'package:volt/features/tenderDetailTransporter/repository/transporter_tender_repo.dart';

void main() {
  testWidgets('shows shipment and vehicle details without tender terms', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) =>
            TransporterTenderBloc(repository: TransporterTenderRepo()),
        child: const MaterialApp(home: TransporterTenderScreens()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shipment ID'), findsOneWidget);
    expect(find.text('SHP-100245'), findsOneWidget);
    expect(find.text('Vehicle Details'), findsOneWidget);
    expect(find.text('IND-30042'), findsOneWidget);
    expect(find.text('Shipment reference'), findsNothing);
    expect(find.text('TND-20031'), findsNothing);
    expect(find.text('Terms / remarks'), findsNothing);
  });
}
