import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ReportFilterCard extends StatelessWidget {
  final String selectedValue;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final List<Widget> fields;
  final VoidCallback onApply;
  final String dropdownLabel;
  final String applyLabel;

  const ReportFilterCard({
    super.key,
    required this.selectedValue,
    required this.items,
    required this.onChanged,
    required this.fields,
    required this.onApply,
    this.dropdownLabel = "Select Filter",
    this.applyLabel = "Apply Filter",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: selectedValue,
            decoration: InputDecoration(
              labelText: dropdownLabel,
              border: const OutlineInputBorder(),
            ),
            items: items,
            onChanged: onChanged,
          ),
          if (fields.isNotEmpty) ...[const SizedBox(height: 12), ...fields],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onApply,
              icon: const Icon(Icons.search),
              label: Text(applyLabel),
            ),
          ),
        ],
      ),
    );
  }
}
