import 'models.dart';

/// Bộ danh mục tỉnh Việt Nam. Server chọn bộ đang dùng qua `province_sets` của GET_APP_CONFIG;
/// app KHÔNG được ghi cứng số tỉnh hay slug — luôn hỏi [ProvinceCatalog].
const defaultProvinceSet = 'VN-63';

/// Dữ liệu cũ (con dấu, hàng đợi) chưa có mã bộ thì thuộc bộ 63 tỉnh.
String provinceSetOf(Object? v) => v is String && v.isNotEmpty ? v : defaultProvinceSet;

/// Tỉnh quản lý hai quần đảo, theo từng bộ danh mục.
const _archipelagoProvince = {
  defaultProvinceSet: (hoangSa: 'da-nang', truongSa: 'khanh-hoa'),
  'VN-34': (hoangSa: 'da-nang', truongSa: 'khanh-hoa'),
};
({String hoangSa, String truongSa}) archipelagoProvinces(String set) => _archipelagoProvince[set] ?? _archipelagoProvince[defaultProvinceSet]!;

/// Danh mục đang dùng + cách quy đổi tỉnh của bộ khác về bộ này.
class ProvinceCatalog {
  ProvinceCatalog(this.set, this.destinations)
      : _own = {for (final d in destinations) d.slug},
        _from = {for (final d in destinations) for (final old in d.mergedFrom) old: d.slug};
  final String set;
  final List<Destination> destinations;
  final Set<String> _own;
  final Map<String, String> _from;

  /// Slug tương ứng trong bộ đang dùng. Trùng tên giữa hai bộ (An Giang, Lâm Đồng…) vẫn tính là hai tỉnh khác nhau,
  /// nên bộ khác phải đi qua bảng nối trước. Chiều 34 → 63 không suy ra được tỉnh cũ chính xác → lấy tỉnh giữ tên.
  String resolve(String slug, String fromSet) {
    if (fromSet == set) return slug;
    return _from[slug] ?? slug;
  }

  bool contains(String slug) => _own.contains(slug);

  /// Con dấu gốc → con dấu hiển thị theo bộ đang dùng. Nhiều tỉnh cũ vào một tỉnh mới thì còn một dấu (ngày sớm nhất);
  /// bản gốc giữ trong [MyStamp.sources] nên đổi bộ qua lại không mất dữ liệu.
  List<MyStamp> project(List<MyStamp> raw) {
    final out = <String, MyStamp>{};
    for (final s in raw) {
      final slug = resolve(s.slug, s.provinceSet), prev = out[slug];
      out[slug] = prev == null
          ? s.merged(slug: slug, provinceSet: set, sources: [s])
          : (s.stampedAt.isBefore(prev.stampedAt) ? s : prev).merged(slug: slug, provinceSet: set, sources: [...prev.sources, s], tripsCount: prev.tripsCount + s.tripsCount);
    }
    return out.values.toList();
  }
}
