import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/AppText.dart';

class ReportSectionTitle extends StatelessWidget {
  final String title;

  const ReportSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppText.SubHeadingText());
  }
}
