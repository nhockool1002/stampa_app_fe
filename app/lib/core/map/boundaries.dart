import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/province_set.dart';

/// Ghi nguồn bắt buộc theo giấy phép của dữ liệu ranh giới (GET_BOUNDARY_PACK lấy từ geoBoundaries).
const boundaryAttribution = 'geoBoundaries';

/// Vùng tô màu trên bản đồ.
typedef MapArea = ({Color color, List<Feature<Polygon>> shapes});

/// Ranh giới các tỉnh của một bộ danh mục.
class BoundaryPack {
  const BoundaryPack({required this.version, required this.provinceSet, required this.shapes});

  /// Bản đóng sẵn trong app (maps/boundaries.py), dựng từ gói cùng phiên bản của server.
  static const bundledAsset = 'assets/map/vn_boundaries.geojson.gz', bundledVersion = '2026-12-24';

  final String version, provinceSet;

  /// destination_slug → các mảnh đa giác.
  final Map<String, List<Feature<Polygon>>> shapes;

  /// [bytes]: GeoJSON, nén gzip hay chưa đều được (có máy chủ web tự giải nén tệp .gz).
  /// Ném [FormatException] khi tệp không đúng dạng.
  factory BoundaryPack.parse(Uint8List bytes, {required String version, String provinceSet = defaultProvinceSet}) {
    final gz = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
    final shapes = <String, List<Feature<Polygon>>>{};
    try {
      final j = jsonDecode(utf8.decode(gz ? const GZipDecoder().decodeBytes(bytes) : bytes)) as Map;
      for (final f in j['features'] as List) {
        final g = f['geometry'] as Map, c = g['coordinates'] as List;
        final polygons = switch (g['type']) { 'Polygon' => [c], 'MultiPolygon' => c, _ => const [] };
        (shapes['${f['properties']['destination_slug']}'] ??= []).addAll([
          for (final rings in polygons)
            Feature(
              geometry: Polygon.from([
                for (final r in rings as List) [for (final p in r as List) Geographic(lon: (p[0] as num).toDouble(), lat: (p[1] as num).toDouble())],
              ]),
            ),
        ]);
      }
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Gói ranh giới không hợp lệ: $e');
    }
    if (shapes.isEmpty) throw const FormatException('Gói ranh giới rỗng');
    return BoundaryPack(version: version, provinceSet: provinceSet, shapes: shapes);
  }
}
