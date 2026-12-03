import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Two-option pill switch: বাংলা | English.
/// The active language sits in a filled teal pill; tapping the other one
/// switches the app language through [LanguageCubit].
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  static const _options = [('bn', 'বাংলা'), ('en', 'English')];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: color.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: color.inputBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (code, label) in _options)
                _Segment(
                  label: label,
                  selected: locale.languageCode == code,
                  onTap: () => context.read<LanguageCubit>().setLocale(code),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: selected ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: AppTextStyles.label.copyWith(
              color: selected ? Colors.white : color.textMuted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
