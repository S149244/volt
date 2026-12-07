import 'package:volt/features/splash/data/repositories/mock_startup_configuration_repository.dart';
import 'package:volt/features/splash/presentation/bloc/splash_bloc.dart';

class InjectionContainer {
  InjectionContainer._();

  static SplashBloc createSplashBloc() {
    return SplashBloc(
      repository: MockStartupConfigurationRepository(),
      previewMode: SplashPreviewMode.fromEnvironment(),
    );
  }
}
