import 'package:flutter/material.dart';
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
              label: Text(preset.label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  final range = DateRangePresets.rangeFor(preset);
                  onPresetSelected(preset, range);
                }
              },
              selectedColor: color.primaryColor.withOpacity(0.2),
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
