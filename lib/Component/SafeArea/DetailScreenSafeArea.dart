import 'package:flutter/material.dart';

import '../../Styles/Color.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class CustomSafeArea extends StatelessWidget {
  final Widget child;

  const CustomSafeArea({
    super.key,
    required this.child
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: AppDecorations.card(),
        child: child
      ),
    );
  }
}
