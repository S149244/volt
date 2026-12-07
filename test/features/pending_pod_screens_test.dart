import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_bloc.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_state.dart';
import 'package:volt/features/capture_pod/presentation/screens/capture_pod_screens.dart';
import 'package:volt/features/capture_pod/repository/capture_pod_repo.dart';
import 'package:volt/features/pod/presentation/bloc/pending_pod_bloc.dart';
import 'package:volt/features/pod/presentation/screens/pending_pod_screens.dart';
import 'package:volt/features/pod/repository/pod_repo.dart';

void main() {
  testWidgets(
    'shows individual POD actions per order and opens selected order',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final pendingPodBloc = PendingPodBloc(repository: PODRepo());
      addTearDown(pendingPodBloc.close);
      final router = GoRouter(
        initialLocation: '/PendingPOD',
        routes: [
          GoRoute(
            path: '/PendingPOD',
            builder: (context, state) => BlocProvider.value(
              value: pendingPodBloc,
              child: const PendingPodScreens(role: DemoRole.distributor),
            ),
          ),
          GoRoute(
            path: '/CapturePOD',
            builder: (context, state) {
              final query = state.uri.queryParameters;
              final affected = query['affectedQuantity'] ?? '4';
              return BlocProvider(
                create: (_) => CapturePodBloc(
                  repository: CapturePodRepo(),
                  initialState: CapturePodState(
                    receivedQuantity: query['receivedQuantity'] ?? '',
                    discrepancyType: affected == '0' ? 'None' : 'Shortage',
                    affectedQuantity: affected,
                    skuRemarks:
                        query['discrepancy'] ?? '4 cases missing at delivery.',
                  ),
                ),
                child: CapturePodScreens(
                  role: state.extra as DemoRole?,
                  shipmentId: query['shipmentId'],
                  orderId: query['orderId'],
                  product: query['product'],
                  shippedQuantity: query['shippedQuantity'],
                  receivedQuantity: query['receivedQuantity'],
                  affectedQuantity: query['affectedQuantity'],
                  discrepancy: query['discrepancy'],
                ),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'You can submit the POD before or after Gate-Out. Submit it within 3 calendar days of Gate-Out.',
        ),
        findsNothing,
      );
      expect(find.text('PEP750 · Pepsi PET 750 ml'), findsOneWidget);
      expect(find.text('FAN750 · Fanta Orange 750 ml'), findsOneWidget);
      expect(find.text('AQF1000 · Aquafina 1 L'), findsOneWidget);

      final fantaRow = find.byKey(const ValueKey('pod-order-SO-100245-02'));
      await tester.ensureVisible(fantaRow);
      expect(
        find.descendant(of: fantaRow, matching: find.text('Submit POD')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: fantaRow, matching: find.byType(FilledButton)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.descendant(of: fantaRow, matching: find.text('Submit POD')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order ID: SO-100245-02'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('FAN750 · Fanta Orange 750 ml'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('FAN750 · Fanta Orange 750 ml'), findsOneWidget);
      expect(find.text('40'), findsWidgets);
      expect(find.text('Received in full'), findsOneWidget);
    },
  );
}
