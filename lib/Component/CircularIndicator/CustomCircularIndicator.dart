import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class CustomCircularIndicator extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;
  final bool withBackground;

  const CustomCircularIndicator({
    super.key,
    this.size = 40.0,
    this.color,
    this.strokeWidth = 4.0,
    this.withBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicatorColor = color ?? theme.primaryColor;

    Widget indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
        backgroundColor: indicatorColor.withValues(alpha: 0.12),
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
      ),
    );

    if (withBackground) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: AppDecorations.card(),
        child: indicator,
      );
    }

    return indicator;
  }
}