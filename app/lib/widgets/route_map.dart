import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/map/map_geo.dart';
import '../core/theme.dart';
import '../data/models.dart';

typedef MapCluster = ({LatLng pos, int count, int seed});

/// Đầu mỗi tuyến có ít nhất hai điểm.
List<LatLng> routeStarts(List<List<LatLng>> routes) => [for (final r in routes) if (r.length > 1) r.first];

/// Lớp phủ đặt theo toạ độ thật trên bản đồ (VD ảnh bật lên khi phát lại).
typedef MapOverlayBuilder = Widget Function(BuildContext context, Offset Function(LatLng) project, Size size);

/// Bản đồ vẽ sẵn, không cần mạng: nền địa hình tối giản + tuyến 4pt có viền + cụm ảnh tròn + vị trí hiện tại.
/// Dùng cho màn Giới thiệu, test, và làm đường lùi của StampaMap khi không tải được bản đồ thật.
class RouteMap extends StatelessWidget {
  const RouteMap({super.key, required this.routes, this.starts, this.clusters = const [], this.current, this.padding = 32, this.insets, this.progress = 1, this.onClusterTap, this.selectedCluster, this.overlayBuilder});
  final List<List<LatLng>> routes;
  /// Điểm xuất phát được đánh dấu; null = đầu mỗi tuyến. Tuyến chia đoạn thì truyền riêng, để chỗ ngắt không thành điểm xuất phát.
  final List<LatLng>? starts;
  final List<MapCluster> clusters;
  final MapOverlayBuilder? overlayBuilder;
  final LatLng? current;
  final double padding;

  /// Vùng chừa riêng từng cạnh (VD bottom sheet, thanh lọc) — mặc định dùng [padding] đều 4 cạnh.
  final EdgeInsets? insets;

  /// 0..1 — phần tuyến đã vẽ (dùng cho Phát lại hành trình).
  final double progress;
  final void Function(int index)? onClusterTap;
  final int? selectedCluster;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return LayoutBuilder(builder: (context, box) {
      final proj = _Projector.fit([for (final r in routes) ...r, ...clusters.map((e) => e.pos), ?current], box.biggest, insets ?? EdgeInsets.all(padding));
      return Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _MapPainter(partsUntil(routes, progress), starts ?? routeStarts(routes), proj, c.mapLand, c.mapWater, c.routeStroke, c.routeCasing, c.borderSubtle, progress))),
        for (final (i, count) in _grouped(proj))
          Builder(builder: (_) {
            final o = proj(clusters[i].pos);
            final sel = selectedCluster == i;
            final d = sel ? 55.0 : 48.0;
            return Positioned(
              left: o.dx - d / 2,
              top: o.dy - d / 2,
              child: GestureDetector(
                onTap: onClusterTap == null ? null : () => onClusterTap!(i),
                child: ClusterPin(seed: clusters[i].seed, count: count, size: d, selected: sel),
              ),
            );
          }),
        if (current != null)
          Builder(builder: (_) {
            final o = proj(current!);
            return Positioned(
              left: o.dx - 10,
              top: o.dy - 10,
              child: const CurrentDot(),
            );
          }),
        if (overlayBuilder != null) Positioned.fill(child: overlayBuilder!(context, proj.call, box.biggest)),
      ]);
    });
  }

  /// Cụm đè lên nhau thì gộp vào cụm đứng trước, cộng số ảnh.
  List<(int, int)> _grouped(_Projector proj) {
    final out = <(int, int)>[];
    for (var i = 0; i < clusters.length; i++) {
      final o = proj(clusters[i].pos);
      final k = i == selectedCluster ? -1 : out.indexWhere((e) => e.$1 != selectedCluster && (proj(clusters[e.$1].pos) - o).distance < 40);
      k < 0 ? out.add((i, clusters[i].count)) : out[k] = (out[k].$1, out[k].$2 + clusters[i].count);
    }
    return out;
  }
}

/// Chấm xanh vị trí hiện tại.
class CurrentDot extends StatelessWidget {
  const CurrentDot({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(color: const Color(0xFF4C8DF6), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(blurRadius: 10, color: Color(0x664C8DF6))]),
      );
}

/// Ảnh tròn 48pt + số ảnh.
class ClusterPin extends StatelessWidget {
  const ClusterPin({super.key, required this.seed, required this.count, required this.size, required this.selected});
  final int seed, count;
  final double size;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    const palette = [Color(0xFF6FA8C9), Color(0xFF9CC5A1), Color(0xFFD98C7A), Color(0xFFB7C97A), Color(0xFF8E7BB8), Color(0xFFD9A066)];
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [palette[seed % 6], palette[(seed + 2) % 6]], begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: selected ? c.brandAccent : (context.isDark ? const Color(0xFFF2F2EE) : Colors.white), width: 3),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Color(0x40000000))],
          ),
          child: const Icon(Icons.photo_outlined, color: Colors.white, size: 20),
        ),
        if (count > 1)
          Positioned(
            right: 0,
            top: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(color: const Color(0xFF1F4D36), borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text('$count', style: const TextStyle(color: Color(0xFFF2F2EE), fontSize: 11, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
            ),
          ),
      ]),
    );
  }
}

class _Projector {
  _Projector(this.minLat, this.minLng, this.scale, this.ox, this.oy);
  final double minLat, minLng, scale, ox, oy;

  static _Projector fit(List<LatLng> pts, Size s, EdgeInsets pad) {
    if (pts.isEmpty) pts = const [LatLng(10, 105), LatLng(12, 108)];
    var minLat = pts.map((e) => e.lat).reduce(min), maxLat = pts.map((e) => e.lat).reduce(max);
    var minLng = pts.map((e) => e.lng).reduce(min), maxLng = pts.map((e) => e.lng).reduce(max);
    final spanLat = max(maxLat - minLat, .02), spanLng = max(maxLng - minLng, .02);
    final w = max(40.0, s.width - pad.horizontal), h = max(40.0, s.height - pad.vertical);
    final scale = min(w / spanLng, h / spanLat);
    final ox = pad.left + (w - spanLng * scale) / 2, oy = pad.top + (h - spanLat * scale) / 2;
    minLat = maxLat - spanLat; // gốc y ở trên cùng
    return _Projector(maxLat, minLng, scale, ox, oy);
  }

  Offset call(LatLng p) => Offset(ox + (p.lng - minLng) * scale, oy + (minLat - p.lat) * scale);
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.routes, this.starts, this.proj, this.land, this.water, this.stroke, this.casing, this.grid, this.progress);
  final List<List<LatLng>> routes;
  final List<LatLng> starts;
  final _Projector proj;
  final Color land, water, stroke, casing, grid;
  final double progress;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = land);
    // Đường đồng mức giả để gợi địa hình
    final r = Random(11);
    final contour = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 9; i++) {
      final cx = r.nextDouble() * s.width, cy = r.nextDouble() * s.height;
      for (var k = 1; k <= 4; k++) {
        c.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 40.0 * k + r.nextDouble() * 30, height: 26.0 * k + r.nextDouble() * 20), contour);
      }
    }
    // Biển (góc phải dưới) cho cảm giác bản đồ
    final sea = Path()
      ..moveTo(s.width, s.height * .45)
      ..quadraticBezierTo(s.width * .78, s.height * .7, s.width * .86, s.height)
      ..lineTo(s.width, s.height)
      ..close();
    c.drawPath(sea, Paint()..color = water);
    for (final route in routes) {
      if (route.length < 2) continue;
      final path = Path()..moveTo(proj(route.first).dx, proj(route.first).dy);
      for (final p in route.skip(1)) {
        final o = proj(p);
        path.lineTo(o.dx, o.dy);
      }
      c.drawPath(path, Paint()
        ..color = casing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);
      c.drawPath(path, Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);
    }
    for (final p in starts) {
      c.drawCircle(proj(p), 6, Paint()..color = casing);
      c.drawCircle(proj(p), 4, Paint()..color = stroke);
    }
  }

  @override
  bool shouldRepaint(_MapPainter o) => o.progress != progress || o.routes != routes || o.land != land;
}

/// Tuyến mini trong suốt cho Trip Card (§4.4).
class MiniRoute extends StatelessWidget {
  const MiniRoute(this.route, {super.key, this.color = Colors.white, this.size = const Size(72, 48)});
  final List<LatLng> route;
  final Color color;
  final Size size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: size, painter: _MiniPainter(route, color));
}

class _MiniPainter extends CustomPainter {
  _MiniPainter(this.route, this.color);
  final List<LatLng> route;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    if (route.length < 2) return;
    final proj = _Projector.fit(route, s, const EdgeInsets.all(4));
    final path = Path()..moveTo(proj(route.first).dx, proj(route.first).dy);
    for (final p in route.skip(1)) {
      final o = proj(p);
      path.lineTo(o.dx, o.dy);
    }
    c.drawPath(path, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_MiniPainter o) => o.route != route;
}
