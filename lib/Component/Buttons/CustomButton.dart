import 'package:flutter/material.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool enabled;
  final double? width;
  final double height;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.title,
    required this.onTap,
    this.isLoading = false,
    this.enabled = true,
    this.width,
    this.height = 50,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      text: title,
      onPressed: onTap,
      isLoading: isLoading,
      enabled: enabled,
      width: width,
      height: height,
      icon: icon,
    );
  }
}
