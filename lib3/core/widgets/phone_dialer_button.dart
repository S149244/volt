import 'package:material_ui/material_ui.dart';

import 'package:volt/core/services/phone_dialer.dart';

/// Reusable call action for phone numbers shown in VOLT contact details.
///
/// Opens the native dialler with the number pre-filled. The user must start the
/// call from the dialler; VOLT never places a call directly.
class PhoneDialerButton extends StatelessWidget {
  const PhoneDialerButton({
    super.key,
    required this.phoneNumber,
    this.label = 'Call',
    this.onUnavailable,
  });

  final String phoneNumber;
  final String label;
  final VoidCallback? onUnavailable;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () async {
        final bool opened = await PhoneDialer.open(phoneNumber);
        if (!opened && context.mounted) {
          onUnavailable?.call();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('The phone dialler could not be opened.'),
            ),
          );
        }
      },
      icon: const Icon(Icons.call_outlined),
      label: Text(label),
    );
  }
}
