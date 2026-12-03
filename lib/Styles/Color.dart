import 'package:flutter/material.dart';

/// App colour tokens.
///
/// The first block is the original palette — kept unchanged because it is
/// referenced across the app. The second block adds the "soft teal" design
/// tokens used by the UI refresh. Prefer these tokens over `Colors.*` literals
/// in new or touched code.
class color{
  // ── Original palette (unchanged) ──────────────────────────────────────────
  static const primaryColor = Color(0xFF0E8290);
  static const secondaryColor = Color(0xFFFFFFFF);
  static const backgroundColor = Color(0xFFFFFFFF);
  static const inputBackgroundColor = Color(0XFFF9F9F9);
  static const inputTextColor = Color(0XFF000000);
  static const buttonBackgroundColor = Color(0XFFF9F9F9);
  static const buttonBackgroundSecondaryColor = Color(0XFFF9F9F9);
  static const cardBackgroundColor = Color(0XFFF9F9F9);
  static const warningColor = Color(0XFFCC3300);
  static const successColor = Color(0XFF22C55E);
  static const infoColor = Color(0xFF2563EB);
  static const neutralColor = Color(0xFF6B7280);
  static const borderColor = Color(0xFFE5E7EB);
  static const textPrimaryColor = Color(0xFF1F2937);
  static const textSecondaryColor = Color(0xFF6B7280);
  static const buttonTextPrimaryColor = Color(0xFFFFFFFF);
  static const buttonTextSecondaryColor = Color(0xFF000000);
  static const appMenuIconColor = Color(0xFFFFFFFF);
  static const highlightColor = Color(0xFFEA580C);

  // ── Soft-teal design tokens (UI refresh) ──────────────────────────────────
  // Brand
  static const primaryLight = Color(0xFF13A3A8);   // gradient end
  static const primaryDark = Color(0xFF0B6E7A);    // pressed / deep gradient end
  static const primaryTint = Color(0xFFE6F4F6);    // icon circles, selected rows
  static const accentOrange = Color(0xFFEA580C);   // tiny highlights only
  static const accentOrangeTint = Color(0xFFFFEDD5);

  // Surfaces
  static const pageBackgroundTop = Color(0xFFF4FAFA);
  static const pageBackgroundBottom = Color(0xFFF7F8FA);
  static const surface = Color(0xFFFFFFFF);         // cards
  static const inputFill = Color(0xFFF3F6F7);
  static const inputBorder = Color(0xFFE3EBEC);
  static const divider = Color(0xFFEEF2F3);

  // Text
  static const textDark = Color(0xFF1F2937);
  static const textMuted = Color(0xFF6B7280);
  static const textHint = Color(0xFF9CA3AF);

  // Semantic
  static const success = Color(0xFF16A34A);
  static const successTint = Color(0xFFDCFCE7);
  static const successText = Color(0xFF166534);
  static const warning = Color(0xFFD97706);
  static const warningTint = Color(0xFFFEF3C7);
  static const warningText = Color(0xFFB45309);
  static const danger = Color(0xFFDC2626);
  static const dangerTint = Color(0xFFFEE2E2);
  static const dangerText = Color(0xFF991B1B);
  static const info = Color(0xFF2563EB);
  static const infoTint = Color(0xFFDBEAFE);
}
