import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';

/// Visual variants shared by [PrimaryButton], [SecondaryButton] and [RedButton].
enum AppButtonVariant { primary, secondary, danger }

/// Shared implementation behind the app's button components.
///
/// Primary: teal gradient + soft glow. Secondary: light teal tint with teal
/// text. Danger: soft red. All use the 8px control radius.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final double? width;
  final double height;
  final Color? textColor;
  final IconData? icon;
  final AppButtonVariant variant;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.variant,
    this.isLoading = false,
    this.enabled = true,
    this.width,
    this.height = 50,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = enabled && !isLoading && onPressed != null;

    final Color defaultFg = switch (variant) {
      AppButtonVariant.primary => Colors.white,
      AppButtonVariant.danger => Colors.white,
      AppButtonVariant.secondary => color.primaryColor,
    };
    final Color fg = textColor ?? defaultFg;
    final TextStyle textStyle = AppTextStyles.button.copyWith(color: fg);

    // Background + glow (painted behind a transparent ElevatedButton so the
    // ripple and focus handling stay Material-native).
    final BoxDecoration decoration = switch (variant) {
      AppButtonVariant.primary => BoxDecoration(
          gradient: active ? AppGradients.primary : null,
          color: active ? null : color.primaryColor.withValues(alpha: 0.45),
          borderRadius: AppRadius.controlAll,
          boxShadow: active ? AppShadows.button : null,
        ),
      AppButtonVariant.danger => BoxDecoration(
          color: active ? color.danger : color.danger.withValues(alpha: 0.45),
          borderRadius: AppRadius.controlAll,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: color.danger.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
      AppButtonVariant.secondary => BoxDecoration(
          color: active ? color.primaryTint : color.inputFill,
          borderRadius: AppRadius.controlAll,
        ),
    };

    final Widget label = Text(
      text,
      style: active ? textStyle : textStyle.copyWith(color: fg.withValues(alpha: 0.7)),
      textAlign: TextAlign.center,
      maxLines: 1,
    );

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: decoration,
        child: ElevatedButton(
          onPressed: active ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: fg,
            disabledForegroundColor: fg.withValues(alpha: 0.7),
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
          ),
          child: isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.6, color: fg),
                )
              : icon != null
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 19, color: fg),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: FittedBox(fit: BoxFit.scaleDown, child: label),
                        ),
                      ],
                    )
                  : FittedBox(fit: BoxFit.scaleDown, child: label),
        ),
      ),
    );
  }
}
