import 'package:material_ui/material_ui.dart';

/// Retained as a compatibility type for older navigation references.
///
/// The standalone P-OS permissions summary has been removed. Camera,
/// Photos/Files and Notifications are requested sequentially from S-09 after
/// the privacy acknowledgement is recorded.
class OtherRequiredPermissionsScreen extends StatelessWidget {
  const OtherRequiredPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
