import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_bloc.dart';
import 'package:volt/features/shippingStore/presentation/screens/shippping_store_screens.dart';
import 'package:volt/features/shippingStore/repository/shippping_store_repo.dart';

void main() {
  testWidgets('confirms receipt and refreshes the authoritative status', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => BlocProvider(
            create: (_) => ShippingStoreBloc(repository: ShippingStoreRepo()),
            child: const ShippingStoreScreens(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Dispatch documents'), findsOneWidget);
    expect(find.text('SHP-100245'), findsOneWidget);
    expect(
      find.text('I confirm that I have received these documents'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Please confirm that you have received the dispatch documents listed above.',
      ),
      findsOneWidget,
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm received'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmation submitted'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your confirmation has been submitted and is being processed.'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Your confirmation has been submitted and is being processed.'),
      findsOneWidget,
    );
    expect(find.text('Refresh status'), findsOneWidget);

    await tester.tap(find.text('Refresh status'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Document receipt confirmed'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Document receipt confirmed'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your confirmation has been acknowledged.'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Your confirmation has been acknowledged.'),
      findsOneWidget,
    );
  });
}
