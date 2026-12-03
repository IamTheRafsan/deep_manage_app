import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';

import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';

class DropDownInputField<T> extends StatelessWidget {
  final T? value;
  final String label;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String? hintText;
  final bool enabled;

  const DropDownInputField({
    super.key,
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
    this.validator,
    this.hintText,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool valueExists = value != null && items.any((item) => item.value == value);
    final T? effectiveValue = valueExists ? value : null;

    return DropdownButtonFormField<T>(
      value: effectiveValue,
      dropdownColor: color.surface,
      borderRadius: AppRadius.controlAll,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: color.textMuted),
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      // Borders, fill and label styling come from the app theme.
      decoration: InputDecoration(
        fillColor: enabled ? color.inputFill : color.divider,
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      ),
      style: AppTextStyles.bodyLarge,
      hint: hintText != null ? Text(hintText!) : null,
      isExpanded: true,
    );
  }
}