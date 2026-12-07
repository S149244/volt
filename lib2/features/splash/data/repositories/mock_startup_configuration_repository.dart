import '../../domain/entities/startup_check_result.dart';
import '../../domain/repositories/startup_configuration_repository.dart';

class MockStartupConfigurationRepository
    implements StartupConfigurationRepository {
  @override
  Future<StartupCheckResult> checkStartupConfiguration() async {
    await Future<void>.delayed(const Duration(milliseconds: 1600));

    // Demo-only response. Replace with the middleware startup/version API.
    return StartupCheckResult.ready();
  }
}
