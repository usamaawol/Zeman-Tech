import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppButtonType { primary, secondary, outline }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool isFullWidth;

  const AppButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isFullWidth = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget buttonChild = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: _getForegroundColor()),
          const SizedBox(width: 10),
        ],
        Text(
          text,
          style: AppTypography.button.copyWith(
            color: _getForegroundColor(),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );

    // Guaranteed minimum height 52dp for effortless touch targets (> 48x48 dp)
    Widget buttonWidget = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52, minWidth: 48),
      child: SizedBox(
        width: isFullWidth ? double.infinity : null,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
          child: buttonChild,
        ),
      ),
    );

    if (type == AppButtonType.primary) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryAccent, AppColors.secondaryAccent],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryAccent.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: buttonWidget,
      );
    } else if (type == AppButtonType.secondary) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
        ),
        child: buttonWidget,
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.textSecondary.withOpacity(0.3)),
        ),
        child: buttonWidget,
      );
    }
  }

  Color _getForegroundColor() {
    switch (type) {
      case AppButtonType.primary:
        return AppColors.primaryBackground;
      case AppButtonType.secondary:
      case AppButtonType.outline:
        return AppColors.textPrimary;
    }
  }
}
