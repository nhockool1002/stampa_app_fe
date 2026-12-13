import 'package:material_ui/material_ui.dart';

/// Semantic color tokens — docs/screens §2.1. Dark = Night Atlas (mặc định), Light = Giấy Hộ chiếu.
@immutable
class StampaColors extends ThemeExtension<StampaColors> {
  const StampaColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.brandPrimary,
    required this.brandAccent,
    required this.celebrate,
    required this.unvisited,
    required this.routeStroke,
    required this.routeCasing,
    required this.scrim,
    required this.mapLand,
    required this.mapWater,
  });

  final Color canvas, surface, surfaceElevated, borderSubtle, textPrimary, textSecondary;
  final Color brandPrimary, brandAccent, celebrate, unvisited, routeStroke, routeCasing, scrim, mapLand, mapWater;

  static const forestStamp = Color(0xFF1F4D36);
  static const mintTrail = Color(0xFF7CC49A);
  static const inkRed = Color(0xFFD9553F);
  static const paper = Color(0xFFF4EFE4);
  static const nightAtlas = Color(0xFF121412);

  static const dark = StampaColors(
    canvas: nightAtlas,
    surface: Color(0xFF1E211F),
    surfaceElevated: Color(0xFF262A27),
    borderSubtle: Color(0x1AF2F2EE),
    textPrimary: Color(0xFFF2F2EE),
    textSecondary: Color(0xFF9DA39E),
    brandPrimary: forestStamp,
    brandAccent: mintTrail,
    celebrate: inkRed,
    unvisited: Color(0xFF3A3F3B),
    routeStroke: mintTrail,
    routeCasing: nightAtlas,
    scrim: Color(0xB80C0E0C),
    mapLand: Color(0xFF1A1D1B),
    mapWater: Color(0xFF101312),
  );

  static const light = StampaColors(
    canvas: paper,
    surface: Color(0xFFFBF8F1),
    surfaceElevated: Color(0xFFEFE8D9),
    borderSubtle: Color(0x1F181C19),
    textPrimary: Color(0xFF181C19),
    textSecondary: Color(0xFF5A625C),
    brandPrimary: forestStamp,
    brandAccent: forestStamp,
    celebrate: inkRed,
    unvisited: Color(0xFFC9C3B6),
    routeStroke: forestStamp,
    routeCasing: paper,
    scrim: Color(0x7A181C19),
    mapLand: Color(0xFFEDE6D6),
    mapWater: Color(0xFFDCE6E4),
  );

  @override
  StampaColors copyWith() => this;

  @override
  StampaColors lerp(ThemeExtension<StampaColors>? other, double t) => t < .5 ? this : (other as StampaColors? ?? this);
}

/// 8 màu vùng / châu lục — §2.2 (giữ nguyên ở cả 2 mode).
class RegionColors {
  static const blue = Color(0xFF7DAAD6); // ĐB sông Hồng · Châu Âu
  static const green = Color(0xFF86C798); // Tây Nguyên & ĐNB · Đông Nam Á
  static const earthYellow = Color(0xFFD6BE76); // Trung du MN phía Bắc · Châu Phi
  static const earthOrange = Color(0xFFDF9B74); // Bắc Trung Bộ · Tây Á / Nam Mỹ
  static const roseBrown = Color(0xFFCFA0A2); // DH Nam Trung Bộ · Đông Á
  static const purple = Color(0xFFB19CD9); // ĐB sông Cửu Long · Bắc Mỹ
  static const teal = Color(0xFF76C7C0); // Biển đảo · Trung Á / Châu Đại Dương
  static const coral = Color(0xFFE38F8B); // Di sản · Nam Á

  static Color forVnRegion(String code) => switch (code) {
        'VN-RRD' => blue,
        'VN-NMM' => earthYellow,
        'VN-NCC' => earthOrange,
        'VN-SCC' => roseBrown,
        'VN-CHSE' => green,
        'VN-MKD' => purple,
        _ => teal,
      };
}

/// Màu mực con dấu theo khu vực (bộ dấu Stampa — docs/stamps).
class InkColors {
  static const _ink = {
    'SEA': [Color(0xFF1F4D36), Color(0xFF2B6448), Color(0xFF7CC49A)],
    'EA': [Color(0xFF9E3B3B), Color(0xFF3E5B84), Color(0xFFE8938B)],
    'NA': [Color(0xFF335870), Color(0xFF4B5E73), Color(0xFF93BAD6)],
    'CA': [Color(0xFF1F6A75), Color(0xFF276B78), Color(0xFF7CC6D0)],
    'SA': [Color(0xFFB55D2B), Color(0xFF8F3E3B), Color(0xFFEDA474)],
    'WA': [Color(0xFF9C5B2D), Color(0xFFA34832), Color(0xFFE2AB7C)],
    'EU': [Color(0xFF2E5885), Color(0xFF4A4E8C), Color(0xFF8FB1DB)],
    'AM': [Color(0xFF5E4B8A), Color(0xFFA35C36), Color(0xFFB3A6DD)],
    'AF': [Color(0xFF8C6B23), Color(0xFF5F6B2E), Color(0xFFD9BC74)],
    'OC': [Color(0xFF1D6B73), Color(0xFF2D6E5A), Color(0xFF7FC8CF)],
    'PO': [Color(0xFF355C7D), Color(0xFF5A6F8A), Color(0xFFA9C6DE)],
  };

  static String base(String region) => switch (region) {
        'AMN' || 'AMC' || 'AMS' => 'AM',
        'AFN' || 'AFW' || 'AFC' || 'AFE' || 'AFS' => 'AF',
        _ => region,
      };

  static Color primary(String region) => _ink[base(region)]?[0] ?? StampaColors.forestStamp;
  static Color dark(String region) => _ink[base(region)]?[2] ?? StampaColors.mintTrail;
}

class Space {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 20.0, xxl = 24.0, xxxl = 32.0;
  static const screen = 20.0; // lề màn hình
}

class Radii {
  static const card = 24.0, tile = 16.0, small = 12.0, pill = 9999.0;
}
