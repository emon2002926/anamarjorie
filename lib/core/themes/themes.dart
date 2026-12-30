import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

/// Clear phone bars with dark icons, on every page: no grey strip behind the
/// clock and no black bar at the bottom.
const SystemUiOverlayStyle appSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemStatusBarContrastEnforced: false,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

const _buttonText = TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 15.5,
  fontWeight: FontWeight.w700,
);
const _buttonPadding = EdgeInsets.symmetric(vertical: 13, horizontal: 18);

OutlineInputBorder _fieldBorder(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

/// App theme, built from the brand colors at the top of [AppColors].
final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: AppFonts.body,
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: AppColors.background,
  canvasColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    surface: AppColors.paper,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.error,
    outline: AppColors.border,
    outlineVariant: AppColors.cardBorder,
    surfaceTint: Colors.transparent,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    systemOverlayStyle: appSystemBars,
    titleTextStyle: TextStyle(
      fontFamily: AppFonts.title,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.paper,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.cardBorder),
    ),
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.cardBorder,
    thickness: 1,
    space: 1,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: AppColors.paper,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  datePickerTheme: DatePickerThemeData(
    backgroundColor: AppColors.paper,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    headerHeadlineStyle: const TextStyle(
      fontFamily: AppFonts.title,
      fontSize: 26,
      fontWeight: FontWeight.w700,
    ),
    headerForegroundColor: AppColors.textPrimary,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColors.paper,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  ),
  splashFactory: InkSparkle.splashFactory,
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      disabledForegroundColor: AppColors.white,
      shape: const StadiumBorder(),
      padding: _buttonPadding,
      textStyle: _buttonText,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: Color(0xFFD9CCBE)),
      shape: const StadiumBorder(),
      padding: _buttonPadding,
      textStyle: _buttonText,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      textStyle: _buttonText,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.paper,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: _fieldBorder(AppColors.border),
    enabledBorder: _fieldBorder(AppColors.border),
    focusedBorder: _fieldBorder(AppColors.primary, 1.6),
    errorBorder: _fieldBorder(AppColors.error),
    focusedErrorBorder: _fieldBorder(AppColors.error, 1.6),
    hintStyle: const TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 15,
      color: AppColors.textHint,
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: AppColors.toast,
    contentTextStyle: const TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.white,
    ),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppColors.primary,
    linearTrackColor: AppColors.creamDarker,
  ),
);

/// [appTheme] in the browns of Home, for the pages that open from Profile. The
/// shared buttons and fields take their colors from it.
final ThemeData warmTheme = appTheme.copyWith(
  colorScheme: appTheme.colorScheme.copyWith(
    primary: AppColors.warm,
    surface: AppColors.warmCard,
    onSurfaceVariant: AppColors.warmMuted,
    outline: AppColors.warmBorder,
    outlineVariant: AppColors.warmBorder,
  ),
  dividerTheme: appTheme.dividerTheme.copyWith(color: AppColors.warmBorder),
  dialogTheme: appTheme.dialogTheme.copyWith(
    backgroundColor: AppColors.warmCard,
  ),
  datePickerTheme: appTheme.datePickerTheme.copyWith(
    backgroundColor: AppColors.warmCard,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.warm,
      foregroundColor: AppColors.white,
      disabledForegroundColor: AppColors.white,
      shape: const StadiumBorder(),
      padding: _buttonPadding,
      textStyle: _buttonText,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.warm,
      side: const BorderSide(color: AppColors.warmBorder),
      shape: const StadiumBorder(),
      padding: _buttonPadding,
      textStyle: _buttonText,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.warm,
      textStyle: _buttonText,
    ),
  ),
  inputDecorationTheme: appTheme.inputDecorationTheme.copyWith(
    fillColor: AppColors.warmPaper,
    border: _fieldBorder(AppColors.warmBorder),
    enabledBorder: _fieldBorder(AppColors.warmBorder),
    focusedBorder: _fieldBorder(AppColors.warm, 1.6),
  ),
  progressIndicatorTheme: appTheme.progressIndicatorTheme.copyWith(
    color: AppColors.warm,
  ),
);
