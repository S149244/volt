/// Device permissions requested once from the S-09 onboarding step.
///
/// Each method is deliberately separate so the Bloc can await one native OS
/// request before starting the next one. A denied result is data, not an error
/// that blocks onboarding.
abstract interface class OnboardingPermissionGateway {
  Future<String> requestCamera();

  Future<String> requestPhotosFiles();

  Future<String> requestNotifications();
}
