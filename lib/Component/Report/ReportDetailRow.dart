import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ReportDetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ReportDetailRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color.primaryColor),
        const SizedBox(width: 8),
        Text("$title: ", style: AppText.BodyText()),
        Expanded(
          child: Text(
            value,
            style: AppText.BodyText(),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
