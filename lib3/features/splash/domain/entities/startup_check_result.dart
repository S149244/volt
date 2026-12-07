class StartupCheckResult {
  final bool configurationLoaded;
  final bool mandatoryUpdateRequired;

  const StartupCheckResult({
    required this.configurationLoaded,
    this.mandatoryUpdateRequired = false,
  });

  factory StartupCheckResult.ready() {
    return const StartupCheckResult(configurationLoaded: true);
  }

  factory StartupCheckResult.failed() {
    return const StartupCheckResult(configurationLoaded: false);
  }

  factory StartupCheckResult.updateRequired() {
    return const StartupCheckResult(
      configurationLoaded: false,
      mandatoryUpdateRequired: true,
    );
  }
}
