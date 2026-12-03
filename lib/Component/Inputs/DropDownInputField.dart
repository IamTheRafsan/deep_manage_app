import 'package:flutter/material.dart';

import 'SearchableSelectField.dart';

/// The app's select field. Same API as before (a list of
/// [DropdownMenuItem]s), but it opens a searchable bottom sheet instead of a
/// pop-up menu, so it stays usable with thousands of entries. Lists of 7 or
/// fewer open without the search box.
///
/// Each item's text is read from its child (Text, or Text wrapped in
/// SizedBox/Padding/Row...) for display and searching.
class DropDownInputField<T> extends StatelessWidget {
  final T? value;
  final String? label;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String? hintText;
  final bool enabled;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry? contentPadding;

  const DropDownInputField({
    super.key,
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
    this.validator,
    this.hintText,
    this.enabled = true,
    this.prefixIcon,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return SearchableSelectField<T>(
      value: value,
      label: label,
      hintText: hintText,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      prefixIcon: prefixIcon,
      contentPadding: contentPadding,
      options: [
        for (final item in items)
          SelectOption<T>(
            value: item.value,
            label: textOf(item.child) ?? item.value?.toString() ?? '',
          ),
      ],
    );
  }

  /// Plain text of a menu item's child widget, or null if it has none.
  static String? textOf(Widget w) {
    if (w is Text) return w.data ?? w.textSpan?.toPlainText();
    if (w is RichText) return w.text.toPlainText();
    if (w is SingleChildRenderObjectWidget && w.child != null) return textOf(w.child!);
    if (w is ProxyWidget) return textOf(w.child);
    if (w is Container && w.child != null) return textOf(w.child!);
    if (w is MultiChildRenderObjectWidget) {
      final parts = w.children.map(textOf).whereType<String>().where((s) => s.isNotEmpty);
      return parts.isEmpty ? null : parts.join(' ');
    }
    return null;
  }
}
