import 'dart:convert';

/// Style OpenFreeMap dùng khi server chưa trả `map_styles` hợp lệ (quyết định PM ở stamppaapp#7).
/// `--dart-define=STAMPA_MAP_BASE=http://localhost:5198`: xem thử gói bản đồ tự dựng (maps/) trước khi đưa lên server.
const _mapBase = String.fromEnvironment('STAMPA_MAP_BASE');
const defaultMapStyles = _mapBase == ''
    ? (light: 'https://tiles.openfreemap.org/styles/liberty', dark: 'https://tiles.openfreemap.org/styles/dark')
    : (light: '$_mapBase/styles/v1/light.json', dark: '$_mapBase/styles/v1/dark.json');
const defaultMapAttribution = 'OpenFreeMap © OpenMapTiles Data from OpenStreetMap';

const stampaMapAttribution = 'Protomaps © OpenStreetMap';

/// Dòng ghi công bắt buộc theo giấy phép của nguồn **đang hiển thị**: app có thể đang dùng style dự phòng,
/// nên với hai nguồn đã biết thì không lấy theo `map_attribution` của server.
String mapAttributionFor(String style, String? fromServer) => style.contains('"stampa:schema"')
    ? stampaMapAttribution
    : style.contains('tiles.openfreemap.org')
        ? defaultMapAttribution
        : fromServer ?? defaultMapAttribution;

/// MapLibre chỉ mở được style qua https (server cũ trả `mapbox://`).
String? httpsStyle(Object? v) => v is String && v.startsWith('https://') ? v : null;

/// Vùng quần đảo của Việt Nam: mọi nhãn và ranh giới có sẵn trong dữ liệu mở đều bị thay bằng nhãn bên dưới.
const vnArchipelagos = [
  (
    name: 'Quần đảo Hoàng Sa\n(Việt Nam)',
    label: [112.0, 16.4],
    ring: [[110.6, 15.3], [113.4, 15.3], [113.4, 17.6], [110.6, 17.6], [110.6, 15.3]],
  ),
  (
    name: 'Quần đảo Trường Sa\n(Việt Nam)',
    label: [114.2, 9.6],
    ring: [[111.0, 6.4], [113.6, 6.4], [115.6, 7.2], [116.8, 9.0], [117.5, 10.5], [117.5, 12.2], [111.0, 12.2], [111.0, 6.4]],
  ),
];

const vnLabelSource = 'stampa-vn-archipelagos', vnLabelLayer = 'stampa-vn-archipelagos-label', vnIslandsLayer = 'stampa-vn-islands-label';

/// Chuẩn hoá style trước khi đưa vào bản đồ:
/// 1. Hoàng Sa, Trường Sa: ẩn nhãn / ranh giới của dữ liệu gốc (và mọi ranh giới trên biển), thêm nhãn của Việt Nam ở mọi mức zoom.
/// 2. Nhãn ưu tiên tiếng Việt, rồi chữ Latin.
///
/// Style của Stampa (maps/style.mjs, dữ liệu Protomaps) đã có sẵn nhãn tiếng Việt: chỉ áp lại mục 1 làm lớp bảo vệ.
///
/// Ném [FormatException] nếu không bảo đảm được mục 1 — khi đó app không dùng style này.
String prepareMapStyle(String source, {required bool dark}) {
  final style = jsonDecode(source);
  if (style is! Map<String, dynamic> || style['layers'] is! List || style['sources'] is! Map) throw const FormatException('Style không hợp lệ');
  final layers = (style['layers'] as List).cast<Map<String, dynamic>>();
  layers.removeWhere((l) => l['id'] == vnLabelLayer);
  final outside = <Object>[
    'all',
    for (final a in vnArchipelagos)
      ['!', ['within', {'type': 'Polygon', 'coordinates': [a.ring]}]],
  ];
  final own = style['metadata'] is Map && (style['metadata'] as Map).containsKey('stampa:schema');
  List? font;
  for (final l in layers) {
    final symbol = l['type'] == 'symbol', border = l['type'] == 'line' && const {'boundary', 'boundaries'}.contains(l['source-layer']);
    if (!symbol && !border) continue;
    if (own && l['id'] == vnIslandsLayer) continue; // tên đảo đã duyệt
    final f = l['filter'];
    if (f != null && !isExpressionFilter(f)) throw FormatException('Lớp ${l['id']} dùng bộ lọc kiểu cũ');
    l['filter'] = [
      ...outside,
      ?f,
      // Ranh giới trên biển trong dữ liệu mở có đường yêu sách quanh hai quần đảo; app du lịch không cần → ẩn hết.
      if (border) ...[['!=', ['get', 'maritime'], 1], ['!=', ['get', 'maritime'], true]],
    ];
    final layout = l['layout'];
    if (!symbol || layout is! Map) continue;
    if (layout['text-font'] case final List t when const {'place', 'places'}.contains(l['source-layer']) && t.every((e) => e is String)) font ??= t;
    if (own) continue;
    if (layout['text-field'] case final t? when jsonEncode(t).contains('name')) {
      layout['text-field'] = ['coalesce', ['get', 'name:vi'], ['get', 'name:latin'], ['get', 'name']];
    }
  }
  if (style['glyphs'] == null || font == null) throw const FormatException('Style không có phông chữ cho nhãn');
  (style['sources'] as Map)[vnLabelSource] = {
    'type': 'geojson',
    'data': {
      'type': 'FeatureCollection',
      'features': [
        for (final a in vnArchipelagos)
          {'type': 'Feature', 'properties': {'name': a.name}, 'geometry': {'type': 'Point', 'coordinates': a.label}},
      ],
    },
  };
  layers.add({
    'id': vnLabelLayer,
    'type': 'symbol',
    'source': vnLabelSource,
    'layout': {
      'text-field': ['get', 'name'],
      'text-font': font,
      'text-size': ['interpolate', ['linear'], ['zoom'], 3, 9, 6, 12, 10, 16],
      'text-allow-overlap': true,
      'text-ignore-placement': true,
    },
    'paint': {
      'text-color': dark ? '#E8E6DC' : '#1F4D36',
      'text-halo-color': dark ? '#121412' : '#FFFFFF',
      'text-halo-width': 1.4,
    },
  });
  return jsonEncode(style);
}

/// Bộ lọc dạng biểu thức (ghép thêm `within` được); kiểu cũ `["==", "class", "x"]` thì không.
bool isExpressionFilter(Object f) {
  if (f is bool) return true;
  if (f is! List || f.isEmpty) return false;
  switch (f.first) {
    case 'all' || 'any':
      return f.skip(1).every((e) => e != null && isExpressionFilter(e as Object));
    case 'none' || '!in' || '!has':
      return false;
    case 'has':
      return f.length < 2 || !const {r'$type', r'$id'}.contains(f[1]);
    case 'in':
      return f.length == 3 && f[1] is List || f.length == 3 && f[2] is List;
    case '==' || '!=' || '<' || '<=' || '>' || '>=':
      return f.length > 3 || f.skip(1).any((e) => e is List);
    default:
      return true;
  }
}
