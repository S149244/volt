import 'package:material_ui/material_ui.dart';

/// Retained as a compatibility type for older navigation references.
///
/// The separate P-OS rationale page was removed from the live journey. The
/// native foreground and Always/background requests are now initiated directly
/// from the S-08 "Continue to OS permission" action.
class LocationPermissionRationaleScreen extends StatelessWidget {
  const LocationPermissionRationaleScreen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
