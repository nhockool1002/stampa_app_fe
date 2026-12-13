import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Thang chữ §2.3: Display 40/48, H1 28/36, H2 22/30, Body 16/24, Caption 13/18 — Be Vietnam Pro.
class AppTheme {
  /// Be Vietnam Pro nhúng trong app (assets/fonts, SIL OFL) — chạy offline, không tải font qua mạng.
  static const font = 'Be Vietnam Pro';

  static ThemeData dark() => _build(StampaColors.dark, Brightness.dark);
  static ThemeData light() => _build(StampaColors.light, Brightness.light);

  static ThemeData _build(StampaColors c, Brightness b) {
    final base = ThemeData(brightness: b, useMaterial3: true);
    const tab = [FontFeature.tabularFigures()];
    final text = base.textTheme.apply(fontFamily: AppTheme.font).copyWith(
      displayLarge: _f(fontSize: 40, height: 48 / 40, fontWeight: FontWeight.w700, fontFeatures: tab),
      displayMedium: _f(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w700, fontFeatures: tab),
      headlineLarge: _f(fontSize: 28, height: 36 / 28, fontWeight: FontWeight.w600),
      headlineMedium: _f(fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w600),
      titleMedium: _f(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w600),
      bodyLarge: _f(fontSize: 16, height: 24 / 16),
      bodyMedium: _f(fontSize: 15, height: 22 / 15),
      labelMedium: _f(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500),
      labelSmall: _f(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w600),
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return base.copyWith(
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: StampaColors.forestStamp,
        brightness: b,
        primary: b == Brightness.dark ? StampaColors.mintTrail : StampaColors.forestStamp,
        surface: c.surface,
        error: StampaColors.inkRed,
      ),
      textTheme: text,
      extensions: [c],
      dividerColor: c.borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
        showDragHandle: true,
        dragHandleColor: c.borderSubtle,
        dragHandleSize: const Size(36, 4),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile), side: BorderSide(color: c.borderSubtle)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: StampaColors.forestStamp,
          foregroundColor: const Color(0xFFF2F2EE),
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: _f(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceElevated,
          foregroundColor: c.textPrimary,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: c.borderSubtle),
          shape: const StadiumBorder(),
          textStyle: _f(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: StampaColors.forestStamp,
        side: BorderSide(color: c.borderSubtle),
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium,
        secondaryLabelStyle: text.labelMedium?.copyWith(color: const Color(0xFFF2F2EE)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: c.canvas.withValues(alpha: b == Brightness.dark ? .9 : .92),
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => _f(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: s.contains(WidgetState.selected) ? c.brandAccent : c.textSecondary,
            )),
        iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.brandAccent : c.textSecondary, size: 24)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? const Color(0xFFF2F2EE) : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? StampaColors.forestStamp : null),
      ),
    );
  }
}

TextStyle _f({double? fontSize, double? height, FontWeight? fontWeight, List<FontFeature>? fontFeatures, Color? color}) =>
    TextStyle(fontFamily: AppTheme.font, fontSize: fontSize, height: height, fontWeight: fontWeight, fontFeatures: fontFeatures, color: color);

extension StampaThemeX on BuildContext {
  StampaColors get sc => Theme.of(this).extension<StampaColors>()!;
  TextTheme get tt => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
