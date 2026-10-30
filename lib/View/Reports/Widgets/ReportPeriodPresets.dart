import 'package:flutter/material.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import '../../../Utility/DateRangePresets.dart';
import '../../../Styles/Color.dart';

class ReportPeriodPresets extends StatelessWidget {
  final PresetType selectedPreset;
  final Function(PresetType, DateTimeRange?) onPresetSelected;

  const ReportPeriodPresets({
    super.key,
    required this.selectedPreset,
    required this.onPresetSelected,
  });

  String _getPresetLabel(PresetType preset, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (preset) {
      case PresetType.today:
        return l10n.today;
      case PresetType.yesterday:
        return l10n.yesterday;
      case PresetType.thisWeek:
        return l10n.thisWeek;
      case PresetType.lastWeek:
        return l10n.lastWeek;
      case PresetType.thisMonth:
        return l10n.thisMonth;
      case PresetType.lastMonth:
        return l10n.lastMonth;
      case PresetType.thisYear:
        return l10n.thisYear;
      case PresetType.custom:
        return l10n.customDateRange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: PresetType.values.map((preset) {
          final isSelected = selectedPreset == preset;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(_getPresetLabel(preset, context)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  final range = DateRangePresets.rangeFor(preset);
                  onPresetSelected(preset, range);
                }
              },
              selectedColor: color.primaryColor.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected ? color.primaryColor : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? color.primaryColor : Colors.grey.shade300,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
