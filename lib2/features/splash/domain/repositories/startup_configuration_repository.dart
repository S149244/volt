import '../entities/startup_check_result.dart';

abstract class StartupConfigurationRepository {
  Future<StartupCheckResult> checkStartupConfiguration();
}
