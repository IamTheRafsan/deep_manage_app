import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class TextInputField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onSuffixPressed;
  final String? Function(String?)? validator;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  const TextInputField({
    super.key,
    this.controller,
    required this.label,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixPressed,
    this.validator,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines = 1,
    this.maxLength,
    this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      enabled: enabled,
      maxLines: maxLines,
      onChanged: onChanged,
      autofocus: autofocus,
      validator: validator,
      style: AppTextStyles.bodyLarge,
      // Borders, fill, label and focus styling come from the app theme
      // (inputDecorationTheme): soft fill, 8px radius, teal focus.
      decoration: InputDecoration(
        fillColor: enabled ? color.inputFill : color.divider,
        labelText: label,
        hintText: hintText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon != null && onSuffixPressed != null
            ? IconButton(
          icon: suffixIcon!,
          color: color.primaryColor,
          onPressed: onSuffixPressed,
        )
            : suffixIcon,
        contentPadding: EdgeInsets.symmetric(
          vertical: maxLines == 1 ? 16 : 12,
          horizontal: 16,
        ),
      ),
    );
  }
}