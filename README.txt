VOLT S-08 / P-OS targeted patch

Replace:
lib/features/onboarding/presentation/screens/location_permission_rationale_screen.dart

Change:
The P-OS explanatory copy remains scrollable, while the primary native-permission action and Return action are pinned in a compact bottom footer. This addresses the off-screen tap/hit-test condition reported for the Continue to location permission action on the 800x600 widget-test surface.

No other files are included. This patch does not change S-01 to S-05, permission state-machine logic, persistence, or native Android/iOS configuration.
