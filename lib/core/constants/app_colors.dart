import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── App brand (Diario de Mama) — set these per project ──────────────────
  static const Color background = Color(0xFFFAF5EE);

  /// Cards, bars, sheets and dialogs.
  static const Color paper = Color(0xFFFFFDF9);
  static const Color textPrimary = Color(0xFF2C221E);
  static const Color textSecondary = Color(0xFF6B5E56);
  static const Color textHint = Color(0xFF7B6E65);

  /// Links, buttons and the open tab: dark enough to read on [background].
  static const Color primary = Color(0xFF7A5A43);

  /// Decoration only: too light for text.
  static const Color primaryLight = Color(0xFFB5937A);
  static const Color primaryDark = Color(0xFF634632);
  static const Color primaryShadow = Color(0xFF704A32);
  static const Color border = Color(0xFFE0D6CC);
  static const Color cardBorder = Color(0xFFE8DFD5);
  static const Color iconSurface = Color(0xFFF7F3EE);

  /// Soft fills behind icons, small labels and days with a memory.
  static const Color tint = Color(0xFFF1E8DD);
  static const Color tintStrong = Color(0xFFE9DCCD);
  static const Color heart = Color(0xFFBB5159);

  // The warmer look of the new design: so far Home, the bottom bar and the diary
  // of a child.
  static const Color warm = Color(0xFF81502F);
  static const Color warmPaper = Color(0xFFFEF7F1);

  /// The painted wall behind them, where it has to end in one color.
  static const Color warmWall = Color(0xFFE5CDB2);

  /// The bottom bar and the Gallery's month line: the sand of the cards on Home.
  static const Color warmBar = Color(0xFFF6E6D5);

  /// The cards on Profile, like the plan card on Home.
  static const Color warmCard = Color(0xFFFBEBDB);

  /// The tabs that are not open, and the quieter text on [warmCard].
  static const Color warmMuted = Color(0xFF735A48);
  static const Color warmTint = Color(0xFFFAE5D3);
  static const Color warmTintStrong = Color(0xFFF5DFC8);
  static const Color warmBorder = Color(0xFFEAD3BE);
  static const List<BoxShadow> warmShadow = [
    BoxShadow(color: Color(0x24704A32), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const Color error = Color(0xFFB3261E);

  /// Messages at the bottom of the screen, and the tint of their icon.
  static const Color toast = Color(0xFF3A2D27);
  static const Color toastSuccess = Color(0xFFA9CBA0);
  static const Color toastInfo = Color(0xFFEBC07E);
  static const Color toastError = Color(0xFFF0A59B);

  // ── Text field (AppTextField defaults) ──────────────────────────────────
  static const Color inputFill = Color(0xFFFFFFFF);
  static const Color inputText = textPrimary;
  static const Color inputHint = textHint;
  static const Color inputLabel = textPrimary;
  static const Color inputIcon = textSecondary;
  static const Color inputBorder = border;
  static const Color inputFocusBorder = primary;

  static const Color cream = Color(0xFFFAF7F2);
  static const Color creamDark = Color(0xFFF0E9E0);
  static const Color creamDarker = Color(0xFFE2D5C8);
  static const Color creamCardBorder = Color(0xFFE2D5C8);

  static const Color teal = Color(0xFF1D9E75);

  static const Color success = teal;
  static const Color successDark = Color(0xFF1A7A56);
  static const Color successDeep = Color(0xFF2E7D5E);
  static const Color successDeepAlt = Color(0xFF2E7D4F);
  static const Color warning = Color(0xFFB07D20);
  static const Color warningDark = Color(0xFF8A6A1F);
  static const Color danger = Color(0xFFB94040);
  static const Color dangerBright = Color(0xFFD94040);
  static const Color dangerBorder = Color(0xFFD98E8E);
  static const Color textDangerSoft = Color(0xFF8A5A5A);

  // ── Status backgrounds (light tints) ───────────────────────────────────
  static const Color successBackground = Color(0xFFE8F5F0);
  static const Color successBackgroundStrong = Color(0xFFD4EFE7);
  static const Color successBackgroundSoft = Color(0xFFEBF5F0);
  static const Color successBackgroundPale = Color(0xFFDFF3EC);
  static const Color trophyBackground = Color(0xFFE3F2EA);
  static const Color preservedBackground = Color(0xFFEAF4F0);
  static const Color warningBackground = Color(0xFFFFF3D6);
  static const Color warningBackgroundSoft = Color(0xFFFFF8E7);
  static const Color dangerBackground = Color(0xFFFBEAEA);
  static const Color dangerBackgroundSoft = Color(0xFFFFEEEE);
  static const Color dangerBackgroundPale = Color(0xFFFDE8E8);
  static const Color dangerBackgroundLighter = Color(0xFFFBE7E7);
  static const Color dangerBackgroundPink = Color(0xFFF6E2E6);
  static const Color highlightBackground = Color(0xFFF3E1E6);
  static const Color quoteBackground = Color(0xFFFBE8C0);
  static const Color neutralCardBackground = Color(0xFFF0EAE2);
  static const Color activeThreadBackground = Color(0xFFFBE6A8);
  static const Color resolvedThreadBackground = Color(0xFFCDE9D6);
  static const Color partnerAvatarBackground = Color(0xFFEBD8DE);
  static const Color avatarBubbleBackground = Color(0xFFEFE6DA);
  static const Color sentBubbleBackground = Color(0xFFD9E7C8);
  static const Color receivedBubbleBackground = Color(0xFFE8C9A3);
  static const Color notificationBadgeBackground = Color(0xFFF7E4E8);
  static const Color progressTrackAmber = Color(0xFFFDE8B6);
  static const Color progressTrackNeutral = Color(0xFFEDE4D8);
  static const Color switchInactiveTrack = Color(0xFF2E3A45);
  static const Color iconBgIndividual = Color(0xFFEFE3D6);
  static const Color iconBgCouple = Color(0xFFF6E3C5);
  static const Color iconBgCaution = Color(0xFFF7D9E3);

  // ── Borders / fields ────────────────────────────────────────────────────
  static const Color borderLight = Color(0xFFE6DDD2);
  static const Color borderMedium = Color(0xFFE0D6CC);
  static const Color borderSoft = Color(0xFFE5DAD0);
  static const Color borderSubtle = Color(0xFFEDE4DA);
  static const Color borderMuted = Color(0xFFCCC0B6);
  static const Color borderField = Color(0xFFE8DED4);
  static const Color borderPale = Color(0xFFE0DED7);
  static const Color neutralFill = Color(0xFFEDE6DC);
  static const Color neutralFillAlt = Color(0xFFE3D9CC);
  static const Color neutralBorderAlt = Color(0xFFD9CFC2);
  static const Color hintText = Color(0xFFB9A9A0);
  static const Color amberBadge = Color(0xFFE0B84D);
  static const Color cancelButtonBackground = Color(0xFFEDE8E3);

  // ── Buttons / dialogs / inputs (shared widgets) ─────────────────────────
  static const Color buttonDefaultFill = Color(0xFF4FAF5A);
  static const Color loadingOverlayPurple = Color(0xFF9B7EBD);
  static const Color loadingOverlayCardBackground = Color(0xFFF5F5DC);
  static const Color loadingOverlayText = Color(0xFF4A4A4A);
  static const Color genericDialogTitle = Color(0xFF1F2A44);
  static const Color premiumGreen = Color(0xFF3D8F47);
  static const Color premiumCardBackground = Color(0xFFF0EFE9);
  static const Color bodyTextAlt = Color(0xFF2B2B2B);
  static const Color inputAccentBorder = Color(0xFF4FAF5A);
  static const Color inputBorderNeutral = Color(0xFF888888);
  static const Color inputFillDark = Color(0xFF141414);
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color ratingOrange = Color(0xFFF5A623);
  static const Color navBorder = Color(0xFFE4EFE5);
  static const Color navInactive = Color(0xFF8A9A8C);
  static const Color dividerDefault = Color(0xFFE4EFE5);
  static const Color dividerTextGrey = Color(0xFF9E9E9E);

  // ── Main app UI palette (green #4FAF5A system) ──────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color screenBgTop = Color(0xFFEFF8F0);
  static const Color screenBgBottom = Color(0xFFF7FCF8);
  static const Color ink = Color(0xFF142018);
  static const Color muted = Color(0xFF6B7A6E);

  /// Brand primary — keep token names for existing screens.
  static const Color brandBlue = Color(0xFF4FAF5A);
  static const Color brandBlueDeep = Color(0xFF3D8F47);
  static const Color brandBlueHeroEnd = Color(0xFF2F6F37);
  static const Color brandBlueSoft = Color(0xFFE8F7EA);
  static const Color brandBlueMist = Color(0xFFC8EBCB);
  static const Color brandBlueSoftAlt = Color(0xFFEAF8EC);
  static const Color brandSky = Color(0xFF7BC884);

  static const Color liveAccent = Color(0xFFFF4D6D);

  static const Color practiceTeal = Color(0xFF2A9D8F);
  static const Color practiceTealDeep = Color(0xFF1F7A6F);
  static const Color practiceTealSoft = Color(0xFFE4F5F2);

  static const Color uiBorder = Color(0xFFD5E8D7);
  static const Color navBarBorder = Color(0xFFE4EFE5);
  static const Color navInactiveBlue = Color(0xFF8A9A8C);

  static const List<Color> categoryTints = [
    Color(0xFFE8F7EA),
    Color(0xFFE4F5F2),
    Color(0xFFF0F8E8),
    Color(0xFFE6F7F4),
    Color(0xFFEEF6E6),
    Color(0xFFE8F4FF),
  ];

  static const List<Color> heroGradient = [
    brandBlue,
    brandBlueDeep,
    brandBlueHeroEnd,
  ];
  static const List<Color> brandBlueGradient = [brandBlue, brandBlueDeep];
  static const List<Color> practiceTealGradient = [
    practiceTeal,
    practiceTealDeep,
  ];

  // ── Subject badge pastels ───────────────────────────────────────────────
  static const Color subjectBadgeBlue = Color(0xFFD8EFD9);
  static const Color subjectBadgeRose = Color(0xFFE8D5D5);
  static const Color subjectBadgeSage = Color(0xFFD8E5D8);
  static const Color subjectBadgeGrey = Color(0xFFE2E4E8);
  static const Color subjectBadgeLavender = Color(0xFFDDD8E8);
  static const Color subjectBadgeTeal = Color(0xFFD5E8E4);
  static const Color subjectBadgePeach = Color(0xFFF0E0D4);
  static const Color subjectBadgeMint = Color(0xFFD4EDE6);

  static const List<Color> subjectBadgeColors = [
    subjectBadgeBlue,
    subjectBadgeRose,
    subjectBadgeSage,
    subjectBadgeGrey,
    subjectBadgeLavender,
    subjectBadgeTeal,
    subjectBadgePeach,
    subjectBadgeMint,
  ];

  // ── Starry background gradients ─────────────────────────────────────────
  static const Color nightNavyDeepest = Color(0xFF050D1A);
  static const Color nightNavyDeep = Color(0xFF0A1628);
  static const Color nightNavyMid = Color(0xFF1A2744);
  static const Color nightNavyLight = Color(0xFF2D4A7C);
  static const Color mysticalDeep = Color(0xFF1A0A28);
  static const Color mysticalMid = Color(0xFF2D1A44);
  static const Color mysticalLight = Color(0xFF4A2D7C);

  ////////////////  legacy app palette (kept for backward compatibility) ////

  static const Color boxBg = Color(0xffEBF4FF);
  static const Color boxBg2 = Color(0xffBDD3EC);
  static const Color appBackground = Color(0xff2D2D2D);
  static const Color appBarBackground = Color(0xffd5ecc5);
  static const Color profileBackground = Color(0x1A2C2B2B);

  static const Color headLineTextColor = Color(0xff00193F);
  static const Color titleTextColor = Color(0xff6B7280);
  static const Color normalTextColor = Color(0xff0F172A);
  static const Color hintTextColor = Color(0xff64748B);
  static const Color strokeColor = Color(0xff939393);

  ////////////////  app primary use blue color
  static const Color primary50 = Color(0xffe6f2ff);
  static const Color primary100 = Color(0xffb0d6ff);
  static const Color primary200 = Color(0xff8ac2ff);
  static const Color primary300 = Color(0xff54a7ff);
  static const Color primary400 = Color(0xff3395ff);
  static const Color primary500 = Color(0xff007bff);
  static const Color primary600 = Color(0xff0070e8);
  static const Color primary700 = Color(0xff0057b5);
  static const Color primary800 = Color(0xff00448c);
  static const Color primary900 = Color(0xff00346b);

  /////////////////////////////////// blue 2 color
  static const Color blue2_50 = Color(0xffe8eefe);
  static const Color blue2_100 = Color(0xffb7cafd);
  static const Color blue2_200 = Color(0xff95b0fc);
  static const Color blue2_300 = Color(0xff648cfb);
  static const Color blue2_400 = Color(0xff4676fa);
  static const Color blue2_500 = Color(0xff1854f9);
  static const Color blue2_600 = Color(0xff164ce3);
  static const Color blue2_700 = Color(0xff113cb1);
  static const Color blue2_800 = Color(0xff0d2e89);
  static const Color blue2_900 = Color(0xff0a2369);

  /////////////////////////////////// green color
  static const Color green50 = Color(0xffe7fbf2);
  static const Color green100 = Color(0xffb5f1d5);
  static const Color green200 = Color(0xff92eac1);
  static const Color green300 = Color(0xff60e1a5);
  static const Color green400 = Color(0xff41db94);
  static const Color green500 = Color(0xff11d279);
  static const Color green600 = Color(0xff0fbf6e);
  static const Color green700 = Color(0xff0c9556);
  static const Color green800 = Color(0xff097443);
  static const Color green900 = Color(0xff075833);

  /////////////////////////////////// dark color
  static const Color dark50 = Color(0xffe9e9e9);
  static const Color dark100 = Color(0xffbababa);
  static const Color dark200 = Color(0xff999999);
  static const Color dark300 = Color(0xff6b6b6b);
  static const Color dark400 = Color(0xff4e4e4e);
  static const Color dark500 = Color(0xff222222);
  static const Color dark600 = Color(0xff1f1f1f);
  static const Color dark700 = Color(0xff181818);
  static const Color dark800 = Color(0xff131313);
  static const Color dark900 = Color(0xff0e0e0e);

  /////////////// white color
  static const Color white50 = Color(0xfffdfdfd);
  static const Color white100 = Color(0xfffafafa);
  static const Color white200 = Color(0xfff7f7f7);
  static const Color white300 = Color(0xfff4f4f4);
  static const Color white400 = Color(0xfff1f1f1);
  static const Color white500 = Color(0xffeeeeee);
  static const Color white600 = Color(0xffd9d9d9);
  static const Color white700 = Color(0xffa9a9a9);
  static const Color white800 = Color(0xff838383);
  static const Color white900 = Color(0xff646464);

  ////////////////Auth Screen Color
  static const Color welcomeTextColor = Color(0xFF333333);
  static const Color labelTextColor = Color(0xFF000000);

  static const Color textFilledColor = Color(0xFFB8ECC5);
  static const Color textFilledBackground = Color(0xFFC4F8D2);
  static const Color frostedGlassColor = Color(0xFF99E1AA);
  static const Color loginBtnColor = Color(0xFF12B76A);
  static const Color btnTextColor = Color(0xFFFFFFFF);
  static const Color softMint = Color(0xFFF5F5F5);
  static const Color softMintBackground = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF5F5F5);
  static const Color primaryBtnColor = Color(0xFFF6CB81);

  static const Color borderColor = Color(0xFF6B7280);

  static const Color buttonFillColor = Color(0xFF4FAF5A);

  ////////////////  legacy unused ThemeData palette (lib/core/themes/themes.dart)
  static const Color themeGreenAccent = Color(0xFF4FAF5A);
  static const Color themePaleGreenBackground = Color(0xFFF7FCF8);
  static const Color themeNavBackground = Color(0xFF2E2E2E);
  static const Color themeCardBackground = Color(0xFFFFFFFF);
}
