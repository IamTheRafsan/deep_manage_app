import 'dart:async';

import 'package:flutter/material.dart';

import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';
import '../../l10n/app_localizations.dart';

/// One choice in a [SearchableSelectField].
///
/// [value] may be null for a "none" choice such as "Walk-in customer" or
/// "No brand". [subtitle] (phone, code, due amount...) is shown under the
/// label and is also searched.
class SelectOption<T> {
  final T? value;
  final String label;
  final String? subtitle;

  const SelectOption({required this.value, required this.label, this.subtitle});
}

/// Form field for lists that can grow large (customers, suppliers, products,
/// categories...). Looks like the app's other inputs; tapping it opens a
/// bottom sheet with a search box and a lazily built list, so it stays fast
/// with thousands of entries.
///
/// For short fixed lists (status, gender, payment type) keep using
/// `DropDownInputField`.
///
/// Local mode (default): pass every choice in [options]; search filters them
/// on the device.
/// Server mode (for later): also pass [onSearch]. The sheet calls it 300 ms
/// after typing stops and shows its results instead. Keep the current
/// selection in [options] so the field can still show its label.
class SearchableSelectField<T> extends StatelessWidget {
  final T? value;
  final String? label;
  final List<SelectOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String? hintText;
  final String? searchHint;
  final bool enabled;
  final Future<List<SelectOption<T>>> Function(String query)? onSearch;
  final Widget? prefixIcon;
  final EdgeInsetsGeometry? contentPadding;

  /// The search box is hidden when there are this many options or fewer
  /// (and no [onSearch]); scanning a short list is quicker than typing.
  static const int searchThreshold = 7;

  const SearchableSelectField({
    super.key,
    required this.value,
    this.label,
    required this.options,
    required this.onChanged,
    this.validator,
    this.hintText,
    this.searchHint,
    this.enabled = true,
    this.onSearch,
    this.prefixIcon,
    this.contentPadding,
  });

  SelectOption<T>? get _selected {
    for (final o in options) {
      if (o.value == value) return o;
    }
    return null;
  }

  Future<void> _open(BuildContext context, FormFieldState<T> field) async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<_Picked<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      backgroundColor: color.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (_) => _SelectSheet<T>(
        title: label ?? hintText ?? '',
        options: options,
        selected: value,
        searchHint: searchHint,
        onSearch: onSearch,
      ),
    );
    if (picked == null) return; // dismissed
    field.didChange(picked.value);
    onChanged(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return FormField<T>(
      initialValue: value,
      // Validate against the parent's current value, like the dropdowns do.
      validator: validator == null ? null : (_) => validator!(value),
      builder: (field) {
        final bool showsText = selected != null || hintText != null;
        return InkWell(
          onTap: enabled ? () => _open(context, field) : null,
          borderRadius: AppRadius.controlAll,
          child: InputDecorator(
            isEmpty: !showsText,
            decoration: InputDecoration(
              labelText: label,
              enabled: enabled,
              fillColor: enabled ? color.inputFill : color.divider,
              contentPadding: contentPadding ?? const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              prefixIcon: prefixIcon,
              errorText: field.errorText,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, color: color.textMuted),
            ),
            child: showsText
                ? Text(
                    selected?.label ?? hintText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: selected != null
                        ? AppTextStyles.bodyLarge
                        : AppTextStyles.bodyLarge.copyWith(color: color.textHint),
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// Wraps the result so a deliberate "none" (null) differs from a dismiss.
class _Picked<T> {
  final T? value;
  const _Picked(this.value);
}

class _SelectSheet<T> extends StatefulWidget {
  final String title;
  final List<SelectOption<T>> options;
  final T? selected;
  final String? searchHint;
  final Future<List<SelectOption<T>>> Function(String query)? onSearch;

  const _SelectSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.searchHint,
    required this.onSearch,
  });

  @override
  State<_SelectSheet<T>> createState() => _SelectSheetState<T>();
}

class _SelectSheetState<T> extends State<_SelectSheet<T>> {
  final _search = TextEditingController();
  Timer? _debounce;
  late List<SelectOption<T>> _results = widget.options;
  bool _loading = false;
  int _requestId = 0;

  bool get _showSearch =>
      widget.onSearch != null ||
      widget.options.length > SearchableSelectField.searchThreshold;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    setState(() {}); // refresh the clear button
    if (widget.onSearch == null) {
      setState(() => _results = _filterLocal(q));
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _runRemote(q));
  }

  /// Every word typed must appear in the label or subtitle, in any order.
  List<SelectOption<T>> _filterLocal(String q) {
    final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return widget.options;
    return widget.options.where((o) {
      final hay = '${o.label} ${o.subtitle ?? ''}'.toLowerCase();
      return words.every(hay.contains);
    }).toList();
  }

  Future<void> _runRemote(String q) async {
    final id = ++_requestId;
    setState(() => _loading = true);
    try {
      final res = await widget.onSearch!(q.trim());
      if (!mounted || id != _requestId) return; // a newer search has started
      setState(() => _results = res);
    } catch (_) {
      if (mounted && id == _requestId) setState(() => _results = const []);
    } finally {
      if (mounted && id == _requestId) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);

    // Searchable (long) lists get a fixed tall sheet, so it doesn't jump as
    // results filter, and the list can fill it and build only visible rows.
    // Short lists keep a compact sheet sized to their content.
    final bool tall = _showSearch;
    final double keyboard = media.viewInsets.bottom;
    final double sheetHeight = media.size.height * (keyboard > 0 ? 0.90 : 0.85);

    final content = Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
          mainAxisSize: tall ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: color.inputBorder,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.sm, 0),
              child: Row(
                children: [
                  Expanded(child: Text(widget.title, style: AppTextStyles.title)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: color.textMuted),
                    tooltip: l.cancel,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
                child: TextField(
                  controller: _search,
                  autofocus: true,
                  onChanged: _onQueryChanged,
                  textInputAction: TextInputAction.search,
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    hintText: widget.searchHint ?? l.selectSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, color: color.textMuted),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18, color: color.textMuted),
                            tooltip: l.clear,
                            onPressed: () {
                              _search.clear();
                              _onQueryChanged('');
                            },
                          ),
                  ),
                ),
              ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Flexible(
              fit: tall ? FlexFit.tight : FlexFit.loose,
              child: _results.isEmpty
                  ? Align(alignment: Alignment.topCenter, child: _empty(l))
                  : ListView.builder(
                      shrinkWrap: !tall,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.lg),
                      itemCount: _results.length,
                      itemBuilder: (context, i) => _tile(_results[i]),
                    ),
            ),
          ],
        ),
    );

    return tall
        ? SizedBox(height: sheetHeight, child: content)
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
            child: content,
          );
  }

  Widget _tile(SelectOption<T> o) {
    final bool isSelected = o.value == widget.selected;
    return Material(
      color: isSelected ? color.primaryTint : Colors.transparent,
      borderRadius: AppRadius.controlAll,
      child: InkWell(
        borderRadius: AppRadius.controlAll,
        onTap: () => Navigator.pop(context, _Picked<T>(o.value)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.label,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: isSelected ? color.primaryColor : color.textDark,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (o.subtitle != null && o.subtitle!.isNotEmpty)
                      Text(o.subtitle!, style: AppTextStyles.caption),
                  ],
                ),
              ),
              if (isSelected)
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.sm),
                  child: Icon(Icons.check_rounded, color: color.primaryColor, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 40, color: color.textHint),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.options.isEmpty && _search.text.isEmpty ? l.noDataAvailable : l.selectNoMatches,
            style: AppTextStyles.body.copyWith(color: color.textMuted),
          ),
        ],
      ),
    );
  }
}
