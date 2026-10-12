import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

/// Central app theme built from the teal brand seed so that every widget that
/// relies on [Theme.of(context)] (icons, ripple, text theme, default buttons)
/// renders on-brand instead of the old blue swatch.
ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: color.primaryColor,
    primary: color.primaryColor,
    brightness: Brightness.light,
  ).copyWith(
    surface: color.backgroundColor,
    error: color.warningColor,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    primaryColor: color.primaryColor,
    scaffoldBackgroundColor: color.backgroundColor,
    splashFactory: InkRipple.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: color.primaryColor,
      foregroundColor: color.buttonTextPrimaryColor,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: color.appMenuIconColor),
    ),
    textTheme: const TextTheme().apply(
      bodyColor: color.textPrimaryColor,
      displayColor: color.textPrimaryColor,
    ),
    iconTheme: const IconThemeData(color: color.primaryColor),
    dividerColor: color.borderColor,
    cardTheme: CardThemeData(
      color: color.secondaryColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: color.borderColor),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: color.inputBackgroundColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: color.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: color.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: color.primaryColor, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.primaryColor,
        foregroundColor: color.buttonTextPrimaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: color.primaryColor),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: color.secondaryColor,
      selectedIconTheme: IconThemeData(color: color.primaryColor),
      selectedLabelTextStyle: TextStyle(color: color.primaryColor),
      unselectedIconTheme: IconThemeData(color: color.neutralColor),
      unselectedLabelTextStyle: TextStyle(color: color.neutralColor),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: color.primaryColor,
    ),
  );
}

