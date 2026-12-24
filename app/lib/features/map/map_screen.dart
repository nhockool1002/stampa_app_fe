import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/route_map.dart';
import '../passport/stamp_unlock.dart';
import 'photo_picker.dart';

// ---------------------------------------------------------------------------
// Tiện ích dùng chung cho Tab Bản đồ (SCR-07 → SCR-10)
// ---------------------------------------------------------------------------

/// Cụm ảnh của 1 địa điểm trong chuyến đi — đặt trên điểm route tương ứng (mock, chưa có toạ độ ảnh thật).
typedef TripCluster = ({LatLng pos, int count, int seed, String name, String placeId, int day, double t, List<Photo> photos});

Set<String> _words(String s) => s.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 1).toSet();

/// Gom ảnh của một ngày theo địa điểm: khớp chú thích ↔ tên địa điểm (≥ 2 từ chung), không khớp thì chia đều theo thứ tự.
List<List<Photo>> groupPhotosByPlace(TripDay day) {
  final groups = [for (final _ in day.places) <Photo>[]];
  if (groups.isEmpty) return groups;
  for (var k = 0; k < day.photos.length; k++) {
    final p = day.photos[k];
    final cw = _words(p.caption);
    var best = -1, bestScore = 1;
    for (var j = 0; j < day.places.length; j++) {
      final score = _words(day.places[j].name).intersection(cw).length;
      if (score > bestScore) {
        best = j;
        bestScore = score;
      }
    }
    if (best < 0) best = (k * day.places.length ~/ day.photos.length).clamp(0, day.places.length - 1);
    groups[best].add(p);
  }
  return groups;
}

/// Cụm ảnh trên tuyến của chuyến đi; `t` (0..1) là vị trí tương đối dọc tuyến (dùng cho Phát lại).
List<TripCluster> tripClusters(Trip trip) {
  final out = <TripCluster>[];
  final n = trip.route.length, d = trip.dayDetails.length;
  if (n == 0 || d == 0) return out;
  for (var i = 0; i < d; i++) {
    final day = trip.dayDetails[i];
    if (day.places.isEmpty) {
      // API không trả địa điểm theo ngày → gom ảnh theo toạ độ (làm tròn 0,01°), đặt lên điểm gần nhất của tuyến.
      final byPos = <String, List<Photo>>{};
      for (final p in day.photos) {
        if (p.pos != null) (byPos['${p.pos!.lat.toStringAsFixed(2)},${p.pos!.lng.toStringAsFixed(2)}'] ??= []).add(p);
      }
      for (final ps in byPos.values) {
        final pos = ps.first.pos!;
        var idx = 0;
        double dist(LatLng a) => (a.lat - pos.lat) * (a.lat - pos.lat) + (a.lng - pos.lng) * (a.lng - pos.lng);
        for (var k = 1; k < n; k++) {
          if (dist(trip.route[k]) < dist(trip.route[idx])) idx = k;
        }
        out.add((pos: pos, count: ps.length, seed: ps.first.seed, name: 'Ngày ${day.day}', placeId: '', day: day.day, t: n > 1 ? idx / (n - 1) : 1.0, photos: ps));
      }
      continue;
    }
    final groups = groupPhotosByPlace(day);
    for (var j = 0; j < day.places.length; j++) {
      if (groups[j].isEmpty) continue;
      final t = (i + (j + 1) / (day.places.length + 1)) / d;
      final idx = (t * (n - 1)).round().clamp(0, n - 1);
      out.add((
        pos: trip.route[idx],
        count: groups[j].length,
        seed: groups[j].first.seed,
        name: day.places[j].name,
        placeId: day.places[j].id,
        day: day.day,
        t: n > 1 ? idx / (n - 1) : 1.0,
        photos: groups[j],
      ));
    }
  }
  return out;
}

enum _MapLayer { satellite, terrain, minimal }

extension on _MapLayer {
  String get label => switch (this) { _MapLayer.satellite => 'Vệ tinh', _MapLayer.terrain => 'Địa hình', _MapLayer.minimal => 'Tối giản' };
  IconData get icon => switch (this) {
        _MapLayer.satellite => Icons.satellite_alt_outlined,
        _MapLayer.terrain => Icons.terrain_outlined,
        _MapLayer.minimal => Icons.layers_clear_outlined,
      };

  /// Mock lớp bản đồ: lọc màu trên bản đồ giả (thay bằng style Mapbox khi tích hợp).
  ColorFilter? get filter => switch (this) {
        _MapLayer.terrain => null,
        _MapLayer.satellite => const ColorFilter.matrix([1.35, 0, 0, 0, -22, 0, 1.45, 0, 0, -18, 0, 0, 1.2, 0, -26, 0, 0, 0, 1, 0]),
        _MapLayer.minimal => const ColorFilter.matrix([.3, .55, .15, 0, 8, .3, .55, .15, 0, 8, .3, .55, .15, 0, 8, 0, 0, 0, 1, 0]),
      };
}

const _peek = .18, _half = .5, _full = .9;
const _onForest = Color(0xFFF2F2EE);
const _tab = [FontFeature.tabularFigures()];

// ---------------------------------------------------------------------------
// SCR-07 Bản đồ Hành trình Chính + SCR-08 Ghi hành trình (sheet)
// ---------------------------------------------------------------------------

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _sheet = DraggableScrollableController();
  String? _tripId; // null = Tất cả hành trình
  _MapLayer _layer = _MapLayer.terrain;
  bool _showMe = false;
  double _extent = _peek;
  int? _selectedCluster;
  final List<LatLng> _trackPhotos = [];

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _snapTo(double size) {
    if (!_sheet.isAttached) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _sheet.jumpTo(size);
    } else {
      _sheet.animateTo(size, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  void _startTracking() {
    _trackPhotos.clear();
    ref.read(trackingProvider.notifier).start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _snapTo(_half);
    });
  }

  Future<void> _addPhoto() async {
    final t = ref.read(trackingProvider);
    if (ref.read(useApiProvider) && t.tripId != null) {
      final at = t.points.isEmpty ? null : t.points.last;
      final n = await pickTripPhotos(context, ref, t.tripId!, lat: at?.lat, lng: at?.lng);
      if (n == 0 || !mounted) return;
      ref.read(trackingProvider.notifier).addPhoto(n);
      if (at != null) setState(() => _trackPhotos.add(at));
      return;
    }
    ref.read(trackingProvider.notifier).addPhoto();
    if (t.points.isNotEmpty) setState(() => _trackPhotos.add(t.points.last));
    _toast('Đã thêm ảnh · tự gắn toạ độ GPS');
  }

  Future<void> _checkIn() async {
    final n = ref.read(myStampsProvider.notifier);
    // Mock: ưu tiên Đắk Nông (để demo modal đóng dấu), sau đó Lâm Đồng (vị trí giả lập hiện tại).
    var slug = 'dak-nong', name = 'Đắk Nông';
    var r = await n.claim(slug, name);
    if (r.already) {
      slug = 'lam-dong';
      name = 'Lâm Đồng';
      r = await n.claim(slug, name);
    }
    if (!mounted) return;
    if (r.already) {
      _toast('Check-in thành công tại $name. Con dấu đã có trong hộ chiếu.');
    } else {
      await showStampUnlock(context, slug: slug, name: name, microcopy: r.microcopy);
    }
  }

  Future<void> _finish() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kết thúc chuyến đi?'),
        content: const Text('Hành trình sẽ được lưu ở chế độ Chỉ mình tôi. Bạn có thể chỉnh sửa và chia sẻ sau.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tiếp tục ghi')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Kết thúc')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final s = ref.read(trackingProvider.notifier).finish();
    setState(_trackPhotos.clear);
    _snapTo(_peek);
    await showDialog<void>(context: context, builder: (ctx) => _FinishSummaryDialog(state: s));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final tracking = ref.watch(trackingProvider);
    final recording = tracking.status != TrackingStatus.idle;
    final tripsAsync = ref.watch(myTripsProvider);
    final trips = tripsAsync.value ?? const <Trip>[];
    final overview = ref.watch(mapOverviewProvider).value ?? const MapOverview();
    final shown = _tripId == null ? trips : trips.where((t) => t.id == _tripId).toList();

    // Dữ liệu bản đồ
    final List<List<LatLng>> routes;
    final List<({LatLng pos, int count, int seed})> clusters;
    final clusterRefs = <({String tripId, TripCluster cl})>[];
    LatLng? current;
    if (recording) {
      routes = [tracking.points];
      clusters = [for (var i = 0; i < _trackPhotos.length; i++) (pos: _trackPhotos[i], count: 1, seed: 40 + i)];
      current = tracking.points.isEmpty ? null : tracking.points.last;
    } else {
      routes = [
        for (final t in shown) t.route,
        // GET_MAP_OVERVIEW: tuyến của các chuyến cũ nằm ngoài danh sách đã tải.
        if (_tripId == null)
          for (final e in overview.routes.entries)
            if (e.value.length > 1 && !trips.any((t) => t.id == e.key && t.route.isNotEmpty)) e.value,
      ];
      for (final t in shown) {
        final cls = tripClusters(t);
        if (_tripId == null && cls.isNotEmpty) {
          // Tổng quan nhiều chuyến: gom mỗi chuyến thành 1 cụm (ảnh bìa + tổng số ảnh) để tuyến đường không bị che.
          final total = cls.fold<int>(0, (s, e) => s + e.count);
          final far = t.route.reduce((a, b) => (b.lat - t.route.first.lat).abs() + (b.lng - t.route.first.lng).abs() >
                  (a.lat - t.route.first.lat).abs() + (a.lng - t.route.first.lng).abs()
              ? b
              : a);
          final c0 = cls.first;
          clusterRefs.add((tripId: t.id, cl: (pos: far, count: total, seed: c0.seed, name: c0.name, placeId: c0.placeId, day: c0.day, t: c0.t, photos: c0.photos)));
        } else {
          for (final cl in cls) {
            clusterRefs.add((tripId: t.id, cl: cl));
          }
        }
      }
      // Cụm ảnh theo toạ độ thật từ server cho các chuyến chưa có chi tiết trên máy.
      final have = {for (final r in clusterRefs) r.tripId};
      for (final cl in overview.clusters) {
        if (have.contains(cl.tripId) || (_tripId != null && _tripId != cl.tripId)) continue;
        clusterRefs.add((tripId: cl.tripId, cl: (pos: cl.pos, count: cl.count, seed: seedOf(cl.tripId), name: '', placeId: '', day: 1, t: 0, photos: const [])));
      }
      clusters = [for (final r in clusterRefs) (pos: r.cl.pos, count: r.cl.count, seed: r.cl.seed)];
      current = _showMe ? const LatLng(11.9404, 108.4583) : null;
    }

    Widget map = RouteMap(
      routes: routes,
      clusters: clusters,
      current: current,
      insets: EdgeInsets.fromLTRB(40, MediaQuery.paddingOf(context).top + 72, 76, MediaQuery.sizeOf(context).height * .18 + 96),
      selectedCluster: recording ? null : _selectedCluster,
      onClusterTap: recording
          ? null
          : (i) {
              setState(() => _selectedCluster = i);
              context.push('/trip/${clusterRefs[i].tripId}');
            },
    );
    final f = _layer.filter;
    if (f != null) map = ColorFiltered(colorFilter: f, child: map);

    final topPad = MediaQuery.paddingOf(context).top;
    final replayId = _tripId ?? (trips.isEmpty ? null : trips.first.id);
    final fabHidden = _extent > .7;

    return Scaffold(
      body: LayoutBuilder(builder: (context, box) {
        final h = box.maxHeight;
        return Stack(children: [
          Positioned.fill(
            child: Semantics(
              label: recording ? 'Bản đồ tuyến đang ghi' : 'Bản đồ hành trình: ${shown.length} chuyến, ${clusters.length} cụm ảnh',
              child: map,
            ),
          ),
          // Thanh lọc chuyến đi (trên cùng)
          Positioned(
            left: 0,
            right: 0,
            top: topPad + Space.sm,
            child: _TripFilterBar(
              trips: trips,
              selected: _tripId,
              enabled: !recording,
              onChanged: (id) => setState(() {
                _tripId = id;
                _selectedCluster = null;
              }),
            ),
          ),
          // Cụm điều khiển nổi (góc phải)
          Positioned(
            right: Space.screen,
            top: topPad + 68,
            child: Column(children: [
              PopupMenuButton<_MapLayer>(
                tooltip: 'Lớp bản đồ',
                initialValue: _layer,
                position: PopupMenuPosition.under,
                color: c.surfaceElevated,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile)),
                onSelected: (l) => setState(() => _layer = l),
                itemBuilder: (_) => [
                  for (final l in _MapLayer.values)
                    PopupMenuItem(
                      value: l,
                      child: Row(children: [
                        Icon(l.icon, size: 20, color: l == _layer ? c.brandAccent : c.textSecondary),
                        const SizedBox(width: Space.md),
                        Expanded(child: Text(l.label, style: context.tt.bodyMedium)),
                        if (l == _layer) Icon(Icons.check, size: 18, color: c.brandAccent),
                      ]),
                    ),
                ],
                child: _MapButton(icon: Icons.layers_outlined, label: 'Lớp bản đồ: ${_layer.label}'),
              ),
              const SizedBox(height: Space.sm),
              _MapButton(
                icon: _showMe || recording ? Icons.my_location : Icons.location_searching,
                label: 'Định vị vị trí hiện tại',
                active: _showMe || recording,
                onTap: () {
                  if (recording) return _toast('Bản đồ đang bám theo vị trí của bạn');
                  setState(() => _showMe = !_showMe);
                  if (_showMe) _toast('Bạn đang ở gần Đà Lạt, Lâm Đồng');
                },
              ),
              const SizedBox(height: Space.sm),
              _MapButton(
                icon: Icons.play_arrow_rounded,
                label: 'Phát lại hành trình',
                onTap: replayId == null || recording ? null : () => context.push('/trip/$replayId/replay'),
              ),
            ]),
          ),
          // Bottom sheet 3 mức Peek / Half / Full
          NotificationListener<DraggableScrollableNotification>(
            onNotification: (n) {
              if ((n.extent - _extent).abs() > .01) setState(() => _extent = n.extent);
              return false;
            },
            child: DraggableScrollableSheet(
              controller: _sheet,
              initialChildSize: _peek,
              minChildSize: _peek,
              maxChildSize: _full,
              snap: true,
              snapSizes: const [_half],
              builder: (context, sc) => DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.card)),
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                  boxShadow: const [BoxShadow(blurRadius: 24, color: Color(0x33000000), offset: Offset(0, -4))],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.card)),
                  child: recording
                      ? _TrackingSheet(
                          controller: sc,
                          state: tracking,
                          onAddPhoto: _addPhoto,
                          onCheckIn: _checkIn,
                          onPauseResume: () {
                            final n = ref.read(trackingProvider.notifier);
                            tracking.status == TrackingStatus.recording ? n.pause() : n.resume();
                          },
                          onFinish: _finish,
                        )
                      : _DaysSheet(
                          controller: sc,
                          trips: shown,
                          all: _tripId == null,
                          loading: tripsAsync.isLoading && trips.isEmpty,
                          onHeaderTap: () => _snapTo(_extent < _half - .05 ? _half : _peek),
                        ),
                ),
              ),
            ),
          ),
          // FAB "Ghi hành trình" / viên thuốc "Đang ghi"
          Positioned(
            right: Space.screen,
            bottom: _extent * h + Space.md,
            child: IgnorePointer(
              ignoring: fabHidden,
              child: AnimatedOpacity(
                opacity: fabHidden ? 0 : 1,
                duration: const Duration(milliseconds: 150),
                child: recording
                    ? _RecordingPill(paused: tracking.status == TrackingStatus.paused, elapsed: tracking.elapsed, onTap: () => _snapTo(_half))
                    : _RecordFab(onTap: _startTracking),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Thành phần SCR-07
// ---------------------------------------------------------------------------

class _TripFilterBar extends StatelessWidget {
  const _TripFilterBar({required this.trips, required this.selected, required this.onChanged, required this.enabled});
  final List<Trip> trips;
  final String? selected;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    Widget chip(String? id, String label, IconData icon) {
      final sel = selected == id;
      return Semantics(
        selected: sel,
        button: true,
        child: Material(
          color: sel ? StampaColors.forestStamp : c.surface.withValues(alpha: .94),
          elevation: 2,
          shadowColor: const Color(0x33000000),
          shape: StadiumBorder(side: BorderSide(color: sel ? StampaColors.forestStamp : c.borderSubtle)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? () => onChanged(id) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(sel ? Icons.check : icon, size: 16, color: sel ? _onForest : c.brandAccent),
                const SizedBox(width: 6),
                Text(label, style: context.tt.labelMedium?.copyWith(color: sel ? _onForest : c.textPrimary, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      );
    }

    return Opacity(
      opacity: enabled ? 1 : .5,
      child: SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: 4),
          children: [
            chip(null, 'Tất cả hành trình', Icons.public),
            for (final t in trips) ...[const SizedBox(width: Space.sm), chip(t.id, t.title, Icons.route_outlined)],
          ],
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.label, this.onTap, this.active = false});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final body = Material(
      color: c.surface.withValues(alpha: .96),
      elevation: 3,
      shadowColor: const Color(0x40000000),
      shape: CircleBorder(side: BorderSide(color: c.borderSubtle)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 48, height: 48, child: Icon(icon, size: 22, color: active ? c.brandAccent : c.textPrimary)),
      ),
    );
    // Nút trong PopupMenuButton (onTap null) vẫn là nút; Tooltip do PopupMenuButton lo.
    if (onTap == null) return Semantics(button: true, label: label, excludeSemantics: true, child: body);
    return Tooltip(message: label, child: Semantics(button: true, label: label, excludeSemantics: true, child: body));
  }
}

class _RecordFab extends StatelessWidget {
  const _RecordFab({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: StampaColors.forestStamp,
        elevation: 6,
        shadowColor: const Color(0x55000000),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: 14),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.radio_button_checked, color: _onForest, size: 20),
              const SizedBox(width: Space.sm),
              Text('Ghi hành trình', style: context.tt.titleMedium?.copyWith(color: _onForest)),
            ]),
          ),
        ),
      );
}

/// Viên thuốc nhỏ ink-red "Đang ghi" — điểm ink-red duy nhất trên màn hình.
class _RecordingPill extends StatefulWidget {
  const _RecordingPill({required this.paused, required this.elapsed, required this.onTap});
  final bool paused;
  final Duration elapsed;
  final VoidCallback onTap;
  @override
  State<_RecordingPill> createState() => _RecordingPillState();
}

class _RecordingPillState extends State<_RecordingPill> with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final _fade = Tween(begin: .25, end: 1.0).animate(_blink);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _RecordingPill old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.paused || MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
      _blink.value = 1;
    } else if (!_blink.isAnimating) {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.paused ? 'Đã tạm dừng' : 'Đang ghi';
    return Semantics(
      button: true,
      label: '$label, ${clock(widget.elapsed)}',
      excludeSemantics: true,
      child: Material(
        color: StampaColors.inkRed,
        elevation: 6,
        shadowColor: const Color(0x55000000),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: widget.onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              FadeTransition(
                opacity: _fade,
                child: Icon(widget.paused ? Icons.pause : Icons.circle, size: widget.paused ? 16 : 10, color: Colors.white),
              ),
              const SizedBox(width: Space.sm),
              Text(label, style: context.tt.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(width: Space.sm),
              Text(clock(widget.elapsed), style: context.tt.labelMedium?.copyWith(color: Colors.white, fontFeatures: _tab)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.only(top: Space.sm, bottom: Space.md),
          width: 36,
          height: 4,
          decoration: BoxDecoration(color: context.sc.textSecondary.withValues(alpha: .4), borderRadius: BorderRadius.circular(Radii.pill)),
        ),
      );
}

String _hm(DateTime d) {
  final l = d.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

/// Sheet thẻ theo ngày (khi KHÔNG ghi).
class _DaysSheet extends StatelessWidget {
  const _DaysSheet({required this.controller, required this.trips, required this.all, required this.loading, required this.onHeaderTap});
  final ScrollController controller;
  final List<Trip> trips;
  final bool all, loading;
  final VoidCallback onHeaderTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final km = trips.fold<double>(0, (s, t) => s + t.distanceKm);
    final title = all ? 'Tất cả hành trình' : (trips.isEmpty ? '' : trips.first.title);
    final sub = all
        ? '${trips.length} chuyến · ${fmtInt(km)} km'
        : (trips.isEmpty ? '' : '${trips.first.days} ngày · ${fmtDec(trips.first.distanceKm)} km · ${trips.first.photosCount} ảnh');

    return ListView(
      controller: controller,
      padding: EdgeInsets.only(bottom: Space.xxxl + MediaQuery.paddingOf(context).bottom),
      children: [
        Semantics(
          button: true,
          label: 'Nhấn để mở rộng hoặc thu gọn danh sách ngày',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onHeaderTap,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _GrabHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, 0, 160, Space.md),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.headlineMedium),
                  const SizedBox(height: 2),
                  Text(sub, style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
                ]),
              ),
            ]),
          ),
        ),
        if (loading)
          const SkeletonList(count: 3)
        else if (trips.isEmpty)
          Padding(
            padding: const EdgeInsets.all(Space.screen),
            child: Text('Chưa có hành trình nào. Nhấn "Ghi hành trình" để bắt đầu.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
          )
        else
          for (final t in trips) ...[
            if (all)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.sm),
                child: Row(children: [
                  Icon(Icons.route_outlined, size: 18, color: c.brandAccent),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(t.title, style: context.tt.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text('${fmtDec(t.distanceKm)} km', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
                ]),
              ),
            _DayCard(
              tripId: t.id,
              seed: t.coverSeed,
              icon: Icons.flag_outlined,
              title: 'Bắt đầu hành trình ${dmy(t.startedAt)}',
              subtitle: 'Khởi hành lúc ${_hm(t.startedAt)}'
                  '${t.dayDetails.isNotEmpty && t.dayDetails.first.places.isNotEmpty ? ' · tới ${t.dayDetails.first.places.first.name}' : ''}',
            ),
            for (final d in t.dayDetails)
              _DayCard(
                tripId: t.id,
                seed: d.photos.isNotEmpty ? d.photos.first.seed : t.coverSeed + d.day,
                title: 'Ngày ${d.day}',
                trailing: '${fmtDec(d.distanceKm)} km',
                subtitle: '${dmy(d.date)} · ${d.places.map((p) => p.name).join(' → ')}',
                photos: d.photos.length,
              ),
          ],
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.tripId, required this.seed, required this.title, required this.subtitle, this.trailing, this.photos = 0, this.icon});
  final String tripId, title, subtitle;
  final String? trailing;
  final int seed, photos;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.sm),
      child: Material(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.tile),
          onTap: () => context.push('/trip/$tripId'),
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Row(children: [
              SizedBox(
                width: 56,
                height: 56,
                child: icon != null
                    ? DecoratedBox(
                        decoration: BoxDecoration(color: StampaColors.forestStamp, borderRadius: BorderRadius.circular(Radii.small)),
                        child: Icon(icon, color: _onForest),
                      )
                    : Stack(fit: StackFit.expand, children: [
                        PhotoBox(seed: seed, radius: Radii.small),
                        if (photos > 0)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(Radii.pill)),
                              child: Text('$photos', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, fontFeatures: _tab)),
                            ),
                          ),
                      ]),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: context.tt.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle, style: context.tt.labelMedium?.copyWith(color: c.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              if (trailing != null) ...[
                const SizedBox(width: Space.sm),
                Text(trailing!, style: context.tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, fontFeatures: _tab)),
              ],
              Icon(Icons.chevron_right, color: c.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SCR-08 Active Tracking Sheet
// ---------------------------------------------------------------------------

class _TrackingSheet extends ConsumerWidget {
  const _TrackingSheet(
      {required this.controller, required this.state, required this.onAddPhoto, required this.onCheckIn, required this.onPauseResume, required this.onFinish});
  final ScrollController controller;
  final TrackingState state;
  final VoidCallback onAddPhoto, onCheckIn, onPauseResume, onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final offline = ref.watch(offlineProvider);
    final paused = state.status == TrackingStatus.paused;
    return ListView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxxl + MediaQuery.paddingOf(context).bottom),
      children: [
        const _GrabHandle(),
        Padding(
          padding: const EdgeInsets.only(right: 172), // chừa chỗ viên thuốc "Đang ghi" ở mức Peek
          child: Row(children: [
            Icon(paused ? Icons.pause_circle_outline : Icons.gps_fixed, size: 20, color: c.brandAccent),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(paused ? 'Đã tạm dừng' : 'Đang ghi hành trình', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium)),
          ]),
        ),
        const SizedBox(height: 2),
        Text(
          '${fmtDec(state.distanceM / 1000)} km · ${clock(state.elapsed)} · ${offline ? 'Lưu ngoại tuyến' : 'GPS tốt'}',
          style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab),
        ),
        const SizedBox(height: Space.lg),
        if (offline) ...[
          Container(
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.small)),
            child: Row(children: [
              Icon(Icons.cloud_off_outlined, size: 18, color: c.textSecondary),
              const SizedBox(width: Space.sm),
              Expanded(child: Text('Không có sóng? Không sao, hành trình vẫn được lưu.', style: context.tt.labelMedium)),
            ]),
          ),
          const SizedBox(height: Space.md),
        ],
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _Metric(value: fmtDec(state.distanceM / 1000), unit: 'km', label: 'Quãng đường')),
          const SizedBox(width: Space.sm),
          Expanded(child: _Metric(value: clock(state.elapsed), label: 'Thời gian')),
          const SizedBox(width: Space.sm),
          Expanded(child: _Metric(value: fmtInt(state.altitudeM), unit: 'm', label: 'Độ cao · TB ${fmtDec(state.avgKmh, 0)} km/h')),
        ]),
        const SizedBox(height: Space.lg),
        Row(children: [
          Expanded(child: _ActionTile(icon: Icons.photo_camera_outlined, label: state.photos > 0 ? 'Chụp / Thêm ảnh (${state.photos})' : 'Chụp / Thêm ảnh', onTap: onAddPhoto)),
          const SizedBox(width: Space.sm),
          Expanded(child: _ActionTile(icon: Icons.where_to_vote_outlined, label: 'Check-in thủ công', onTap: onCheckIn)),
          const SizedBox(width: Space.sm),
          Expanded(child: _ActionTile(icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded, label: paused ? 'Tiếp tục' : 'Tạm dừng', onTap: onPauseResume)),
        ]),
        const SizedBox(height: Space.lg),
        OutlinedButton.icon(onPressed: onFinish, icon: const Icon(Icons.stop_rounded), label: const Text('Kết thúc chuyến đi')),
        const SizedBox(height: Space.lg),
        Text(
          'Ghi nền tiết kiệm pin · điểm GPS lưu trên máy và tự đồng bộ khi có mạng. Dùng Check-in thủ công khi điện thoại tắt GPS nền.',
          style: context.tt.labelMedium?.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label, this.unit});
  final String value, label;
  final String? unit;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: '$label: $value ${unit ?? ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.tile)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(TextSpan(children: [
              TextSpan(text: value, style: context.tt.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontFeatures: _tab)),
              if (unit != null) TextSpan(text: ' $unit', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            ])),
          ),
          const SizedBox(height: 2),
          Text(label, maxLines: 2, style: context.tt.labelSmall?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
        ]),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Material(
      color: c.surfaceElevated,
      borderRadius: BorderRadius.circular(Radii.tile),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.tile),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.all(Space.sm),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: c.brandAccent),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: context.tt.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

class _FinishSummaryDialog extends StatelessWidget {
  const _FinishSummaryDialog({required this.state});
  final TrackingState state;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    Widget row(IconData i, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(i, size: 18, color: c.textSecondary),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(label, style: context.tt.bodyMedium)),
            Text(value, style: context.tt.titleMedium?.copyWith(fontFeatures: _tab)),
          ]),
        );
    return AlertDialog(
      backgroundColor: c.surface,
      icon: Icon(Icons.flag_circle_outlined, size: 40, color: c.brandAccent),
      title: const Text('Hoàn thành chuyến đi'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        row(Icons.route_outlined, 'Quãng đường', '${fmtDec(state.distanceM / 1000)} km'),
        row(Icons.timer_outlined, 'Thời gian', clock(state.elapsed)),
        row(Icons.speed_outlined, 'Tốc độ TB', '${fmtDec(state.avgKmh, 0)} km/h'),
        row(Icons.photo_outlined, 'Ảnh', '${state.photos}'),
        const SizedBox(height: Space.sm),
        Text('Đã lưu ở chế độ Chỉ mình tôi. Bạn có thể đổi quyền riêng tư trong Chi tiết chuyến đi.', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
        FilledButton(
          onPressed: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push('/trip/${state.tripId ?? 'trp_dalat'}'); // chuyến vừa ghi đã lưu trong SQLite
          },
          child: const Text('Xem chuyến đi'),
        ),
      ],
    );
  }
}
