import 'package:maplibre/maplibre.dart';

import '../../data/models.dart';

/// Nơi DUY NHẤT đổi toạ độ của Stampa/API `[lat, lng]` sang MapLibre `[lng, lat]`.
Geographic toGeo(LatLng p) => Geographic(lon: p.lng, lat: p.lat);

Feature<LineString> toLine(List<LatLng> route) => Feature(geometry: LineString.from([for (final p in route) toGeo(p)]));

/// Khung bao; mở rộng tối thiểu ~2 km để 1 điểm đơn lẻ không bị phóng quá sát.
GeoBox? boundsOf(Iterable<LatLng> pts, {double minSpan = .02}) {
  if (pts.isEmpty) return null;
  var s = 90.0, n = -90.0, w = 180.0, e = -180.0;
  for (final p in pts) {
    if (p.lat < s) s = p.lat;
    if (p.lat > n) n = p.lat;
    if (p.lng < w) w = p.lng;
    if (p.lng > e) e = p.lng;
  }
  final dLat = (minSpan - (n - s)) / 2, dLng = (minSpan - (e - w)) / 2;
  if (dLat > 0) (s, n) = (s - dLat, n + dLat);
  if (dLng > 0) (w, e) = (w - dLng, e + dLng);
  return GeoBox(west: w, south: s.clamp(-85, 85).toDouble(), east: e, north: n.clamp(-85, 85).toDouble());
}

/// Toàn Việt Nam, gồm Hoàng Sa và Trường Sa.
const vietnamPoints = [LatLng(8.3, 102.1), LatLng(23.4, 114.4)];

/// Như [routeUntil] cho tuyến gồm nhiều đoạn rời: tiến độ tính trên cả tuyến, chỗ ngắt thì nhảy qua chứ không vẽ đường nối.
List<List<LatLng>> partsUntil(List<List<LatLng>> parts, double progress) {
  if (progress >= 1) return parts;
  final x = progress.clamp(0.0, 1.0) * (parts.fold(0, (s, p) => s + p.length) - 1);
  final out = <List<LatLng>>[];
  var start = 0;
  for (final p in parts) {
    if (start > x) break;
    if (p.length > 1) out.add(routeUntil(p, (x - start) / (p.length - 1)));
    start += p.length;
  }
  return out;
}

/// Phần tuyến đã đi ở tiến độ 0..1, điểm cuối nội suy để chuyển động mượt.
List<LatLng> routeUntil(List<LatLng> route, double progress) {
  if (route.length < 2 || progress >= 1) return route;
  final x = progress.clamp(0.0, 1.0) * (route.length - 1), i = x.floor(), f = x - i;
  final a = route[i], b = route[i + 1];
  return [...route.take(i + 1), LatLng(a.lat + (b.lat - a.lat) * f, a.lng + (b.lng - a.lng) * f)];
}
