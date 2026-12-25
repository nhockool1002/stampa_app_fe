import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/map/boundaries.dart';
import '../core/map/map_geo.dart';
import '../core/map/map_style.dart';
import '../core/theme.dart';
import '../core/tokens.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'route_map.dart';
import 'skeleton.dart';

/// Bản đồ dùng chung của app. Màn hình chỉ biết widget này, không biết plugin bản đồ bên dưới.
/// Không tải được style, thiết bị không vẽ được… → tự quay về [RouteMap] vẽ sẵn, tuyến vẫn hiện.
class StampaMap extends ConsumerStatefulWidget {
  const StampaMap({
    super.key,
    required this.routes,
    this.starts,
    this.areas = const [],
    this.clusters = const [],
    this.current,
    this.padding = 32,
    this.insets,
    this.progress = 1,
    this.onClusterTap,
    this.selectedCluster,
    this.interactive = true,
    this.follow,
    this.smoothFollow = false,
    this.focus,
    this.overlayBuilder,
    this.attributionInsets = const EdgeInsets.all(6),
  });

  final List<List<LatLng>> routes;

  /// Điểm xuất phát được đánh dấu; null = đầu mỗi tuyến (xem [RouteMap.starts]).
  final List<LatLng>? starts;

  /// Vùng tô màu dưới nhãn (tỉnh đã đến).
  final List<MapArea> areas;
  final List<MapCluster> clusters;
  final LatLng? current;
  final double padding;

  /// Vùng bị che (bottom sheet, thanh lọc): nội dung được canh vào phần còn lại.
  final EdgeInsets? insets;

  /// 0..1 — phần tuyến đã vẽ.
  final double progress;
  final void Function(int index)? onClusterTap;
  final int? selectedCluster;

  /// false = bản đồ nằm trong trang cuộn, không giành thao tác một ngón của màn hình.
  final bool interactive;

  /// Camera bám theo điểm này; null = canh vừa toàn bộ nội dung.
  final LatLng? follow;

  /// true khi [follow] đổi theo từng khung hình (phát lại): camera trượt mượt thay vì chạy từng hoạt cảnh.
  final bool smoothFollow;

  /// Vùng hiển thị khi không có tuyến / cụm ảnh nào. null = toàn Việt Nam.
  final ({LatLng pos, double radiusKm})? focus;
  final MapOverlayBuilder? overlayBuilder;
  final EdgeInsets attributionInsets;

  @override
  ConsumerState<StampaMap> createState() => _StampaMapState();
}

class _StampaMapState extends ConsumerState<StampaMap> {
  static const _followZoom = 14.0;
  MapController? _map;
  Timer? _watchdog;
  bool _ready = false, _failed = false;
  double? _fitZoom;
  final _clock = Stopwatch();
  ({double lat, double lng, double zoom})? _follow;

  EdgeInsets get _insets => widget.insets ?? EdgeInsets.all(widget.padding);

  List<LatLng> _content(StampaMap w) {
    final pts = [for (final r in w.routes) ...r, for (final c in w.clusters) c.pos, ?w.current];
    if (pts.isNotEmpty) return pts;
    final f = w.focus;
    if (f == null) return vietnamPoints;
    final dLat = f.radiusKm / 111.32, dLng = dLat / max(.2, cos(f.pos.lat * pi / 180));
    return [LatLng(f.pos.lat - dLat, f.pos.lng - dLng), LatLng(f.pos.lat + dLat, f.pos.lng + dLng)];
  }

  /// Nội dung đổi hẳn (chọn chuyến khác, tải xong dữ liệu) → canh lại camera. Cụm ảnh hiện dần khi phát lại thì không.
  int _signature(StampaMap w) => Object.hash(
        Object.hashAll([for (final r in w.routes) if (r.isNotEmpty) Object.hash(r.first.lat, r.first.lng, r.last.lat, r.last.lng, r.length)]),
        w.routes.any((r) => r.length > 1) ? 0 : Object.hashAll([for (final c in w.clusters) Object.hash(c.pos.lat, c.pos.lng)]),
        w.current == null,
        w.focus,
      );

  CameraUpdate _fit() => CameraUpdate.bounds(boundsOf(_content(widget))!, maxZoom: 15);

  CameraUpdate _initial() => switch (widget.follow) {
        final f? when !widget.smoothFollow => CameraUpdate.position(center: toGeo(f), zoom: _followZoom),
        _ => _fit(),
      };

  void _move(CameraUpdate u) {
    final m = _map;
    if (m == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      m.moveCamera(u).ignore();
    } else {
      m.animateCamera(u, animation: const CameraAnimation.ease(duration: Duration(milliseconds: 600))).ignore();
    }
  }

  @override
  void didUpdateWidget(StampaMap old) {
    super.didUpdateWidget(old);
    final m = _map, f = widget.follow;
    if (m == null || !_ready) return;
    if (f == null) {
      if (old.follow != null || _signature(old) != _signature(widget)) _move(_fit());
      return;
    }
    final moved = old.follow?.lat != f.lat || old.follow?.lng != f.lng;
    if (!moved) return;
    final cam = m.camera;
    if (widget.smoothFollow && cam != null) {
      // Tính theo thời gian thực: máy vẽ chậm thì camera vẫn không tụt lại sau đầu tuyến.
      final dt = old.follow == null || !old.smoothFollow ? 0.0 : min(_clock.elapsedMicroseconds / 1e6, .5);
      _clock
        ..reset()
        ..start();
      final from = dt == 0 ? (lat: cam.center.lat, lng: cam.center.lon, zoom: cam.zoom) : _follow ?? (lat: cam.center.lat, lng: cam.center.lon, zoom: cam.zoom);
      final target = min((_fitZoom ?? cam.zoom) + 1.8, _followZoom);
      final k = 1 - exp(-10 * dt), kz = 1 - exp(-1.5 * dt);
      final next = _follow = (lat: from.lat + (f.lat - from.lat) * k, lng: from.lng + (f.lng - from.lng) * k, zoom: from.zoom + (target - from.zoom) * kz);
      m.moveCamera(CameraUpdate.position(center: toGeo(LatLng(next.lat, next.lng)), zoom: next.zoom)).ignore();
    } else {
      // Bắt đầu bám thì phóng tới; đang bám thì giữ mức zoom người dùng chọn.
      _move(CameraUpdate.position(center: toGeo(f), zoom: old.follow == null ? _followZoom : null));
    }
  }

  void _fail(String why) {
    debugPrint('StampaMap → bản đồ vẽ sẵn: $why');
    _watchdog?.cancel();
    if (mounted && !_failed) setState(() => _failed = true);
  }

  void _retry() {
    setState(() {
      _failed = _ready = false;
      _map = null;
    });
    ref.invalidate(mapStyleProvider);
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final style = ref.watch(mapStyleProvider(dark));
    if (style.isLoading && !style.hasValue && !_failed) return const _MapLoading();
    final json = style.value;
    if (json == null || _failed) return _fallback(context);
    return _real(context, json);
  }

  Widget _fallback(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: RouteMap(
            routes: widget.routes,
            starts: widget.starts,
            clusters: widget.clusters,
            current: widget.current,
            padding: widget.padding,
            insets: widget.insets,
            progress: widget.progress,
            onClusterTap: widget.onClusterTap,
            selectedCluster: widget.selectedCluster,
            overlayBuilder: widget.overlayBuilder,
          ),
        ),
        if (widget.interactive)
          Positioned(
            left: widget.attributionInsets.left,
            bottom: widget.attributionInsets.bottom,
            child: TextButton.icon(
              onPressed: _retry,
              style: TextButton.styleFrom(backgroundColor: context.sc.surface.withValues(alpha: .92), visualDensity: VisualDensity.compact),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Tải lại bản đồ'),
            ),
          ),
      ]);

  Widget _real(BuildContext context, String json) {
    final c = context.sc, dark = context.isDark;
    final lines = [for (final r in partsUntil(widget.routes, widget.progress)) if (r.length > 1) toLine(r)];
    final starts = [for (final p in widget.starts ?? routeStarts(widget.routes)) Feature(geometry: Point(toGeo(p)))];
    if (!_ready) _watchdog ??= Timer(const Duration(seconds: 15), () => _fail('quá 15 giây chưa vẽ được'));

    Widget map = MapLibreMap(
      options: MapOptions(
        style: MapStyle.json(json),
        initCamera: _initial(),
        minZoom: 2,
        maxZoom: 18,
        maxPitch: const PitchLimit.fixed(0),
        padding: _insets,
        loadColor: c.mapLand,
        gestures: widget.interactive
            ? const MapGestures(twoFingerDrag: null)
            // Nằm trong trang cuộn mà có cụm ảnh bấm được: một ngón vẫn cuộn trang, hai ngón điều khiển bản đồ.
            : widget.onClusterTap != null
                ? const MapGestures.cooperative(touchHint: 'Dùng hai ngón để di chuyển bản đồ', scrollWheelHint: 'Giữ Ctrl hoặc ⌘ và cuộn để phóng bản đồ', hintBuilder: _hint)
                : const MapGestures.none(),
      ),
      onMapCreated: (m) => _map = m,
      onStyleLoaded: (_) async {
        _watchdog?.cancel();
        if (!mounted) return;
        // Dữ liệu (toạ độ tỉnh, tuyến…) có thể tới sau khi tạo bản đồ nhưng trước khi vẽ xong → canh lại một lần.
        if (!_ready) _map?.moveCamera(_initial()).ignore();
        setState(() => _ready = true);
        try {
          _fitZoom = (await _map?.cameraFor(_fit()))?.zoom;
        } catch (_) {}
      },
      onError: (e) {
        // Lỗi từng mảnh bản đồ khi mất mạng thì bỏ qua: nền trống nhưng tuyến vẫn hiện.
        if (!_ready && const {MapErrorKind.style, MapErrorKind.styleParse, MapErrorKind.render}.contains(e.kind)) _fail('${e.kind}: ${e.message}');
      },
      layers: [
        for (final a in widget.areas)
          PolygonLayer(polygons: a.shapes, color: .literal(a.color), opacity: .literal(dark ? .34 : .28), outlineColor: .literal(a.color), anchor: const .belowLabels()),
        PolylineLayer(polylines: lines, color: .literal(c.routeCasing), width: const .literal(7)),
        PolylineLayer(polylines: lines, color: .literal(c.routeStroke), width: const .literal(4)),
        CircleLayer(points: starts, color: .literal(c.routeStroke), radius: const .literal(4), strokeColor: .literal(c.routeCasing), strokeWidth: const .literal(2)),
      ],
      children: [
        if (widget.current case final p?)
          WidgetLayer(markers: [Marker(point: toGeo(p), size: const Size.square(20), child: const CurrentDot())]),
        WidgetLayer(
          allowInteraction: true,
          cluster: WidgetLayerCluster(
            size: const Size.square(56),
            radius: 64,
            maxZoom: 16,
            builder: (_, g) {
              final pins = [for (final m in g.markers) ((m.child as PinPointer).child as _Pin).cluster];
              return ClusterPin(seed: pins.first.seed, count: pins.fold(0, (s, p) => s + p.count), size: 48, selected: false);
            },
          ),
          markers: [
            // Cụm đang chọn vẽ sau cùng để nằm trên.
            for (final i in [for (var i = 0; i < widget.clusters.length; i++) if (i != widget.selectedCluster) i, ?_validSelection])
              Marker(
                point: toGeo(widget.clusters[i].pos),
                size: const Size.square(64),
                // Chạm thì tới cụm ảnh; kéo, phóng bắt đầu từ cụm ảnh vẫn điều khiển bản đồ.
                child: PinPointer(
                  child: _Pin(cluster: widget.clusters[i], selected: i == widget.selectedCluster, onTap: widget.onClusterTap == null ? null : () => widget.onClusterTap!(i)),
                ),
              ),
          ],
        ),
        if (widget.overlayBuilder case final build?)
          LayoutBuilder(
            builder: (context, box) {
              final m = MapController.maybeOf(context);
              CameraPosition.maybeOf(context); // vẽ lại khi camera đổi
              return m == null ? const SizedBox.shrink() : build(context, (p) => m.toScreenLocation(toGeo(p)), box.biggest);
            },
          ),
      ],
    );
    // Thẻ tĩnh không có nút nào để bấm: bản đồ không nhận thao tác, nhưng cú chạm vẫn tới thẻ bao ngoài (mở toàn màn hình).
    if (!widget.interactive && widget.onClusterTap == null) map = AbsorbPointer(child: map);

    return Stack(children: [
      Positioned.fill(child: map),
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedOpacity(
            opacity: _ready ? 0 : 1,
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250),
            child: _ready ? const SizedBox.shrink() : const _MapLoading(),
          ),
        ),
      ),
      Positioned(
        left: widget.attributionInsets.left,
        right: widget.attributionInsets.right,
        bottom: widget.attributionInsets.bottom,
        child: Align(alignment: Alignment.centerLeft, child: _Attribution([mapAttributionFor(json, ref.watch(appConfigProvider).value?.mapAttribution), if (widget.areas.isNotEmpty) boundaryAttribution].join(' · '))),
      ),
    ]);
  }

  int? get _validSelection => switch (widget.selectedCluster) { final i? when i >= 0 && i < widget.clusters.length => i, _ => null };
}

/// Cú chạm tới [child], nhưng bản đồ phía sau cũng nhận: kéo hoặc phóng bắt đầu từ cụm ảnh vẫn điều khiển bản đồ.
class PinPointer extends SingleChildRenderObjectWidget {
  const PinPointer({super.key, required super.child});
  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderPinPointer();
}

class _RenderPinPointer extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    super.hitTest(result, position: position);
    return false;
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.cluster, required this.selected, this.onTap});
  final MapCluster cluster;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Center(
        child: Semantics(
          button: onTap != null,
          label: 'Cụm ${cluster.count} ảnh',
          child: GestureDetector(onTap: onTap, child: ClusterPin(seed: cluster.seed, count: cluster.count, size: selected ? 55 : 48, selected: selected)),
        ),
      );
}

/// Gợi ý thao tác nằm sát mép trên: giữa bản đồ thì bị các cụm ảnh che mất.
Widget _hint(BuildContext context, CooperativeHint _, String text) => Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.all(Space.sm),
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 6),
        decoration: BoxDecoration(color: context.sc.surface.withValues(alpha: .94), borderRadius: BorderRadius.circular(Radii.pill)),
        child: Text(text, style: context.tt.labelMedium?.copyWith(color: context.sc.textPrimary)),
      ),
    );

class _MapLoading extends StatelessWidget {
  const _MapLoading();
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Đang tải bản đồ',
        child: Skeleton(child: ColoredBox(color: context.sc.mapLand, child: const SizedBox.expand())),
      );
}

/// Ghi nguồn — bắt buộc theo giấy phép dữ liệu OpenStreetMap (ODbL).
class _Attribution extends StatelessWidget {
  const _Attribution(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      link: true,
      child: GestureDetector(
        onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'), mode: LaunchMode.externalApplication).ignore(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: c.surface.withValues(alpha: .8), borderRadius: BorderRadius.circular(Radii.small)),
          child: Text(text, style: context.tt.labelSmall?.copyWith(fontSize: 9, letterSpacing: 0, color: c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
