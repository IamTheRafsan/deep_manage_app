import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class AppText{

    static TextStyle AppBarHeading(){
      return TextStyle(
        fontSize: 18,
        color: color.buttonTextPrimaryColor,
        fontWeight: FontWeight.w400
      );
    }

    static TextStyle buttonText(){
      return TextStyle(
        fontSize: 16,
        color: color.buttonTextPrimaryColor,
        );
    }

    static TextStyle buttonSecondaryText(){
      return TextStyle(
        fontSize: 16,
        color: color.buttonTextSecondaryColor,
      );
    }

    static TextStyle HeadingText(){
      return TextStyle(
        fontSize: 24,
        color: color.primaryColor,
        fontWeight: FontWeight.w700,
      );
    }

    static TextStyle HeadingTextWhite(){
      return TextStyle(
        fontSize: 24,
        color: color.secondaryColor,
        fontWeight: FontWeight.w500,
      );
    }

    static TextStyle SubHeadingText(){
      return TextStyle(
        fontSize: 14,
        color: color.primaryColor,
        fontWeight: FontWeight.w500,
      );
    }

    static TextStyle BodyText(){
      return TextStyle(
        fontSize: 14,
        color: color.primaryColor,
      );
    }

    static TextStyle BodyTextBold(){
      return TextStyle(
        fontSize: 14,
        color: color.primaryColor,
        fontWeight: FontWeight.w600
      );
    }

    static TextStyle InputText(){
      return TextStyle(
        fontSize: 16,
        color: color.inputTextColor,
      );
    }

}

/// Type scale for the UI refresh (Hind Siliguri, supports Bengali + Latin).
///
/// These mirror the [TextTheme] built in `AppTheme.dart`, so screens can use
/// either `Theme.of(context).textTheme.*` or these constants. Prefer these over
/// ad-hoc `TextStyle(fontSize: …)` literals in new or touched code.
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'HindSiliguri';

  /// Line height that fits Bengali vowel marks without the font's very tall
  /// default (≈1.62) inflating every fixed-height box.
  static const double lineHeight = 1.35;

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    height: lineHeight,
    leadingDistribution: TextLeadingDistribution.even,
    color: color.textDark,
  );

  /// Big numbers (dashboard totals, checkout total).
  static final TextStyle display = _base.copyWith(fontSize: 28, fontWeight: FontWeight.w700);
  /// Page-level headings.
  static final TextStyle headline = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700);
  /// App bar titles, sheet titles.
  static final TextStyle titleLarge = _base.copyWith(fontSize: 18, fontWeight: FontWeight.w600);
  /// Card titles.
  static final TextStyle title = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  /// Emphasised body / list item titles.
  static final TextStyle titleSmall = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  /// Default body text.
  static final TextStyle body = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400);
  /// Larger body text (input values).
  static final TextStyle bodyLarge = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w400);
  /// Captions, helper text, secondary info.
  static final TextStyle caption = _base.copyWith(
      fontSize: 12, fontWeight: FontWeight.w400, color: color.textMuted);
  /// Button labels.
  static final TextStyle button = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w600);
  /// Field labels, chips, small badges.
  static final TextStyle label = _base.copyWith(
      fontSize: 12, fontWeight: FontWeight.w500, color: color.textMuted);
  /// Section headings inside the menu (small, grey).
  static final TextStyle overline = _base.copyWith(
      fontSize: 12, fontWeight: FontWeight.w600, color: color.textMuted, letterSpacing: 0.4);
}