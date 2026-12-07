import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/features/splash/domain/entities/startup_check_result.dart';
import 'package:volt/features/splash/domain/repositories/startup_configuration_repository.dart';
import 'package:volt/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:volt/features/splash/presentation/screens/splash_screen.dart';

class FakeStartupConfigurationRepository
    implements StartupConfigurationRepository {
  @override
  Future<StartupCheckResult> checkStartupConfiguration() async {
    return StartupCheckResult.ready();
  }
}

void main() {
  group('VOLT S-01 Splash Screen', () {
    testWidgets('displays the startup state', (tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => SplashBloc(
            repository: FakeStartupConfigurationRepository(),
            previewMode: SplashPreviewMode.startup,
          )..add(const SplashStarted()),
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Loading configuration…'), findsOneWidget);
      expect(find.text('Varun Beverages Limited'), findsOneWidget);
    });

    testWidgets('displays configuration failure state', (tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => SplashBloc(
            repository: FakeStartupConfigurationRepository(),
            previewMode: SplashPreviewMode.failed,
          )..add(const SplashStarted()),
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Configuration failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('displays mandatory update state', (tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => SplashBloc(
            repository: FakeStartupConfigurationRepository(),
            previewMode: SplashPreviewMode.mandatoryUpdate,
          )..add(const SplashStarted()),
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Update required'), findsOneWidget);
      expect(find.text('Update application'), findsOneWidget);
    });
  });
}
