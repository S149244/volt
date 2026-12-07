import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/shipmentTracking/presentation/bloc/shipment_tracking_bloc.dart';
import 'package:volt/features/shipmentTracking/presentation/screens/shipment_tracking_screens.dart';
import 'package:volt/features/shipmentTracking/repository/shipment_tracking_repo.dart';

void main() {
  testWidgets(
    'shipment details omit tender, support, POD, and document cards',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bloc = ShipmentTrackingBloc(repository: ShipmentTrackingRepo());
      addTearDown(bloc.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: const MaterialApp(
            home: ShipmentTrackingScreens(role: DemoRole.transporter),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open shipment').first);
      await tester.pumpAndSettle();

      expect(find.text('SHP-100245'), findsOneWidget);
      expect(find.text('SKU / quantity / instructions'), findsOneWidget);
      expect(find.text('Order / tender / schedule'), findsNothing);
      expect(find.text('Tracking / support'), findsNothing);
      expect(find.text('POD Status'), findsNothing);
      expect(find.text('Related documents'), findsNothing);
      expect(find.text('TND-20031'), findsNothing);
      expect(find.text('IND-30042'), findsNothing);
      expect(find.text('Track shipment'), findsOneWidget);
    },
  );
}
