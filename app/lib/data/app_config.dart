import '../core/map/map_style.dart';
import 'province_set.dart';

/// Phần của GET_APP_CONFIG mà bản đồ và danh mục tỉnh dùng. Trường nào server chưa trả thì có giá trị mặc định.
class AppConfig {
  const AppConfig({this.lightStyle, this.darkStyle, this.mapAttribution = defaultMapAttribution, this.provinceSet = defaultProvinceSet});

  /// null = server chưa trả URL https → dùng [defaultMapStyles].
  final String? lightStyle, darkStyle;
  final String mapAttribution;

  /// Bộ danh mục tỉnh Việt Nam đang dùng: `province_sets: {"VN": "VN-63"}`.
  final String provinceSet;

  factory AppConfig.fromJson(Map<String, dynamic> j) {
    final styles = j['map_styles'], sets = j['province_sets'], attr = j['map_attribution'];
    final set = sets is Map ? sets['VN'] : null;
    return AppConfig(
      lightStyle: httpsStyle(styles is Map ? styles['light'] : null),
      darkStyle: httpsStyle(styles is Map ? styles['dark'] : null),
      mapAttribution: attr is String && attr.trim().isNotEmpty ? attr.trim() : defaultMapAttribution,
      provinceSet: set is String && set.isNotEmpty ? set : defaultProvinceSet,
    );
  }

  /// Các URL style thử lần lượt: của server trước, OpenFreeMap sau.
  List<String> stylesFor({required bool dark}) => {?(dark ? darkStyle : lightStyle), dark ? defaultMapStyles.dark : defaultMapStyles.light}.toList();
}
