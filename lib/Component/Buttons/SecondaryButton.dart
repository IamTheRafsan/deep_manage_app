import 'package:flutter/material.dart';
import 'package:deep_manage_app/Component/Buttons/AppButton.dart';

/// Light teal tinted secondary action.
///
/// Public API unchanged; rendering is shared via [AppButton].
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final double? width;
  final double height;
  final Color? textColor;
  final IconData? icon;

  SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.width,
    this.height = 50,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      text: text,
      onPressed: onPressed,
      variant: AppButtonVariant.secondary,
      isLoading: isLoading,
      enabled: enabled,
      width: width,
      height: height,
      textColor: textColor,
      icon: icon,
    );
  }
}
