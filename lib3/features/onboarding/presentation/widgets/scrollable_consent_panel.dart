import 'package:material_ui/material_ui.dart';

import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';

/// Consent/notice surface shared by S-08 and S-09.
///
/// The complete panel (including its title) is scrollable. Keeping the title
/// outside the scroll view and placing an Expanded child below it overflowed
/// when the panel viewport became short under large text scaling.
class ScrollableConsentPanel extends StatefulWidget {
  const ScrollableConsentPanel({
    super.key,
    required this.title,
    required this.content,
    required this.viewportHeight,
  });

  final String title;
  final Widget content;
  final double viewportHeight;

  @override
  State<ScrollableConsentPanel> createState() =>
      _ScrollableConsentPanelState();
}

class _ScrollableConsentPanelState extends State<ScrollableConsentPanel> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: widget.viewportHeight,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        thickness: 3,
        radius: const Radius.circular(8),
        child: SingleChildScrollView(
          controller: _scrollController,
          primary: false,
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  style: AppTypography.body.copyWith(color: AppColors.navy),
                ),
                const SizedBox(height: 12),
                widget.content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConsentCheckboxRow extends StatelessWidget {
  const ConsentCheckboxRow({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.enabled = true,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: InkWell(
        onTap: enabled ? () => onChanged(!value) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: Checkbox(
                  value: value,
                  onChanged: enabled
                      ? (checked) => onChanged(checked ?? false)
                      : null,
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.grey, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
