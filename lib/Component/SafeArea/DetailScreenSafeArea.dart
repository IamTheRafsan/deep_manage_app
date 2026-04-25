import 'package:flutter/material.dart';

import '../../Styles/Color.dart';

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
        decoration: BoxDecoration(
          color: color.cardBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: child
      ),
    );
  }
}
