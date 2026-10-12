import 'package:flutter/material.dart';

/// A drop-in replacement for [MaterialPageRoute] that gives every screen
/// an iOS-style slide-from-right transition.
///
/// Usage – identical to [MaterialPageRoute]:
/// ```dart
/// Navigator.push(context, AppPageRoute(builder: (ctx) => MyScreen()));
/// ```
class AppPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  AppPageRoute({required this.builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Incoming screen slides in from the right
            final slideTween = Tween<Offset>(
              begin: const Offset(1.0, 0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.fastOutSlowIn));

            // Outgoing screen slides slightly left (iOS parallax effect)
            final outgoingTween = Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.3, 0),
            ).chain(CurveTween(curve: Curves.fastOutSlowIn));

            return SlideTransition(
              position: outgoingTween.animate(secondaryAnimation),
              child: SlideTransition(
                position: slideTween.animate(animation),
                child: child,
              ),
            );
          },
        );
}
