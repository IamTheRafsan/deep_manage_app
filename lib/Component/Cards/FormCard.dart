import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:flutter/material.dart';

/// White rounded card that holds a form's fields and buttons, so add / edit
/// screens float on the soft page gradient like the rest of the app.
class FormCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const FormCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
        AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.xxl),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: AppDecorations.card(),
      child: child,
    );
  }
}
