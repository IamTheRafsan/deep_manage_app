import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

/// Central app theme — "soft teal" refresh.
///
/// Every Material widget that reads [Theme.of(context)] (buttons, inputs,
/// cards, dialogs, sheets, snackbars, pickers, chips…) picks its look up from
/// here, so screens get the refreshed style without per-screen styling.
/// Buttons and input fields use an 8px radius; other surfaces follow the
/// soft-teal design tokens in `AppTokens.dart`.
ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: color.primaryColor,
    primary: color.primaryColor,
    brightness: Brightness.light,
  ).copyWith(
    primary: color.primaryColor,
    onPrimary: Colors.white,
    primaryContainer: color.primaryTint,
    onPrimaryContainer: color.primaryDark,
    secondary: color.primaryLight,
    onSecondary: Colors.white,
    tertiary: color.accentOrange,
    surface: color.surface,
    onSurface: color.textDark,
    onSurfaceVariant: color.textMuted,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: color.surface,
    surfaceContainerLow: color.surface,
    surfaceContainer: color.surface,
    surfaceContainerHigh: color.surface,
    surfaceContainerHighest: color.inputFill,
    outline: color.inputBorder,
    outlineVariant: color.divider,
    error: color.danger,
    onError: Colors.white,
    errorContainer: color.dangerTint,
    onErrorContainer: color.dangerText,
  );

  final TextTheme textTheme = TextTheme(
    displayLarge: AppTextStyles.display.copyWith(fontSize: 34),
    displayMedium: AppTextStyles.display.copyWith(fontSize: 30),
    displaySmall: AppTextStyles.display,
    headlineLarge: AppTextStyles.headline.copyWith(fontSize: 26),
    headlineMedium: AppTextStyles.headline.copyWith(fontSize: 24),
    headlineSmall: AppTextStyles.headline,
    titleLarge: AppTextStyles.titleLarge,
    titleMedium: AppTextStyles.title,
    titleSmall: AppTextStyles.titleSmall,
    bodyLarge: AppTextStyles.bodyLarge,
    bodyMedium: AppTextStyles.body,
    bodySmall: AppTextStyles.caption,
    labelLarge: AppTextStyles.button,
    labelMedium: AppTextStyles.label,
    labelSmall: AppTextStyles.label.copyWith(fontSize: 11.5),
  );

  final RoundedRectangleBorder controlShape =
      RoundedRectangleBorder(borderRadius: AppRadius.controlAll);

  OutlineInputBorder inputBorder(Color c, {double width = 1}) => OutlineInputBorder(
        borderRadius: AppRadius.controlAll,
        borderSide: BorderSide(color: c, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppTextStyles.fontFamily,
    textTheme: textTheme,
    primaryTextTheme: textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
    primaryColor: color.primaryColor,
    scaffoldBackgroundColor: color.pageBackgroundTop,
    canvasColor: color.surface,
    cardColor: color.surface,
    dividerColor: color.divider,
    splashFactory: InkRipple.splashFactory,

    // ── App bar (gradient + rounded corners are applied by CustomAppBar) ────
    appBarTheme: AppBarTheme(
      backgroundColor: color.primaryColor,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: color.appMenuIconColor),
      actionsIconTheme: const IconThemeData(color: color.appMenuIconColor),
      titleTextStyle: AppTextStyles.titleLarge.copyWith(color: Colors.white),
    ),

    iconTheme: const IconThemeData(color: color.primaryColor),

    // ── Cards: white, no hard border, soft teal shadow ──────────────────────
    cardTheme: CardThemeData(
      color: color.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: color.primaryColor.withValues(alpha: 0.35),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),

    // ── Input fields: soft fill, 8px radius, teal focus ─────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: color.inputFill,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
      border: inputBorder(color.inputBorder),
      enabledBorder: inputBorder(color.inputBorder),
      focusedBorder: inputBorder(color.primaryColor, width: 1.5),
      errorBorder: inputBorder(color.danger),
      focusedErrorBorder: inputBorder(color.danger, width: 1.5),
      disabledBorder: inputBorder(color.divider),
      labelStyle: AppTextStyles.body.copyWith(color: color.textMuted),
      floatingLabelStyle: AppTextStyles.body.copyWith(
          color: color.primaryColor, fontWeight: FontWeight.w500),
      hintStyle: AppTextStyles.body.copyWith(color: color.textHint),
      helperStyle: AppTextStyles.caption,
      errorStyle: AppTextStyles.caption.copyWith(color: color.danger),
      prefixIconColor: color.primaryColor,
      suffixIconColor: color.textMuted,
    ),

    // ── Buttons: 8px radius ─────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: color.primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: color.primaryColor.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white70,
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: AppTextStyles.button,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        shape: controlShape,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: color.primaryColor,
        foregroundColor: Colors.white,
        textStyle: AppTextStyles.button,
        shape: controlShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: color.primaryColor,
        side: const BorderSide(color: color.primaryColor),
        textStyle: AppTextStyles.button,
        shape: controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: color.primaryColor,
        textStyle: AppTextStyles.titleSmall,
        shape: controlShape,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: color.primaryColor,
      foregroundColor: Colors.white,
      elevation: 4,
      highlightElevation: 6,
      shape: controlShape,
      extendedTextStyle: AppTextStyles.button,
    ),

    // ── Dialogs & bottom sheets: 24px, no tint ──────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: color.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetAll),
      titleTextStyle: AppTextStyles.titleLarge,
      contentTextStyle: AppTextStyles.body.copyWith(color: color.textMuted),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: color.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: color.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      dragHandleColor: color.inputBorder,
    ),

    // ── Snackbars ───────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: color.textDark,
      contentTextStyle: AppTextStyles.body.copyWith(color: Colors.white),
      actionTextColor: color.primaryLight,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.small)),
    ),

    // ── Menus, dropdowns, pickers ───────────────────────────────────────────
    popupMenuTheme: PopupMenuThemeData(
      color: color.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      textStyle: AppTextStyles.body,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: AppTextStyles.bodyLarge,
      menuStyle: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(color.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.controlAll)),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: color.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: color.primaryColor,
      headerForegroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetAll),
      todayBorder: const BorderSide(color: color.primaryColor),
    ),

    // ── Selection controls ──────────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? color.primaryColor : Colors.transparent),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: const BorderSide(color: color.textHint, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? color.primaryColor : color.textHint),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? Colors.white : color.textHint),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? color.primaryColor : color.inputFill),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? Colors.transparent : color.inputBorder),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: color.primaryTint,
      selectedColor: color.primaryColor,
      labelStyle: AppTextStyles.label.copyWith(color: color.primaryDark),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    ),

    // ── Misc ────────────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(color: color.divider, thickness: 1),
    listTileTheme: ListTileThemeData(
      iconColor: color.primaryColor,
      titleTextStyle: AppTextStyles.titleSmall,
      subtitleTextStyle: AppTextStyles.caption,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: color.primaryColor,
      unselectedLabelColor: color.textMuted,
      indicatorColor: color.primaryColor,
      labelStyle: AppTextStyles.titleSmall,
      unselectedLabelStyle: AppTextStyles.body,
      dividerColor: color.divider,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: color.textDark.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      textStyle: AppTextStyles.caption.copyWith(color: Colors.white),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: color.surface,
      surfaceTintColor: Colors.transparent,
      endShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(AppRadius.sheet)),
      ),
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
      linearTrackColor: color.primaryTint,
      circularTrackColor: Colors.transparent,
    ),
  );
}

/// The pre-refresh theme, kept verbatim so screens that must not change
/// (the Welcome screen) render exactly as before.
ThemeData buildLegacyTheme() {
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

