import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';

class CustomRadioButton extends StatelessWidget {
  const CustomRadioButton({super.key, required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : AppColors.white,
        shape: BoxShape.circle,
        border: isSelected
            ? null
            : Border.all(
          color: AppColors.primary,
          width: 2,
        ),
      ),
    );
  }
}