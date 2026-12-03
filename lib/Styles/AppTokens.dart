import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

/// Corner radii. Buttons and inputs use [control] (8); everything else follows
/// the soft-teal design.
class AppRadius {
  AppRadius._();

  static const double control = 8;   // buttons, input fields
  static const double card = 18;     // white content cards
  static const double appBar = 20;   // bottom corners of the top app bar
  static const double sheet = 24;    // bottom sheets, dialogs, bottom nav bar
  static const double small = 8;     // small chips / thumbnails
  static const double tile = 14;     // tiles / panels nested inside a card
  static const double pill = 999;    // badges, status pills, icon circles

  static final BorderRadius controlAll = BorderRadius.circular(control);
  static final BorderRadius cardAll = BorderRadius.circular(card);
  static final BorderRadius sheetAll = BorderRadius.circular(sheet);
  static const BorderRadius sheetTop =
      BorderRadius.vertical(top: Radius.circular(sheet));
  static const BorderRadius appBarBottom =
      BorderRadius.vertical(bottom: Radius.circular(appBar));
}

/// Spacing scale (8-pt based).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;   // page padding, gap between cards
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 32;

  static const double page = lg;
  static const double cardGap = lg;
  static const double cardPadding = lg;

  /// Height of the content hidden behind the bottom navigation bar; scrollable
  /// pages add this to their bottom padding so the last item stays visible.
  static const double bottomNavClearance = 24;

  /// Extra bottom padding for lists that have a bottom-right Add button,
  /// so the last card can scroll clear of it.
  static const double fabClearance = 88;
}

/// Shadows — soft, teal-tinted, never harsh.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x140E8290), // teal @ 8%
      blurRadius: 24,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x400E8290), // teal @ 25%
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> appBar = [
    BoxShadow(
      color: Color(0x380E8290), // teal @ 22%
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> bottomNav = [
    BoxShadow(
      color: Color(0x330E8290), // teal @ 20%
      blurRadius: 24,
      offset: Offset(0, -4),
    ),
  ];
}

/// Gradients used by the refresh.
class AppGradients {
  AppGradients._();

  static const LinearGradient primary = LinearGradient(
    colors: [color.primaryColor, color.primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Top app bar and bottom navigation bar.
  static const LinearGradient bar = LinearGradient(
    colors: [color.primaryColor, color.primaryLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient bottomBar = LinearGradient(
    colors: [color.primaryColor, color.primaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Soft page background.
  static const LinearGradient page = LinearGradient(
    colors: [color.pageBackgroundTop, color.pageBackgroundBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Reusable decorations.
class AppDecorations {
  AppDecorations._();

  /// Standard white lifted card.
  static BoxDecoration card({Color background = color.surface}) => BoxDecoration(
        color: background,
        borderRadius: AppRadius.cardAll,
        boxShadow: AppShadows.card,
      );

  /// Soft tinted circle behind an icon.
  static BoxDecoration iconCircle(Color tint) => BoxDecoration(
        color: tint,
        shape: BoxShape.circle,
      );
}

/// Motion durations from the design system.
class AppMotion {
  AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Duration surfaceExit = Duration(milliseconds: 160);
  static const Curve enterCurve = Cubic(0.2, 0, 0, 1);
}
