import 'dart:math' as math;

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
import 'map_screen.dart' show TripCluster, tripClusters;

const _tab = [FontFeature.tabularFigures()];
const _baseMs = 12000;
const _mapPad = 40.0;

/// SCR-09 Phát lại hành trình & Xuất video (mock: bản đồ giả 2D thay camera Mapbox 3D).
class ReplayScreen extends ConsumerStatefulWidget {
  const ReplayScreen({super.key, required this.tripId});
  final String tripId;

  @override
  ConsumerState<ReplayScreen> createState() => _ReplayScreenState();
}

class _ReplayScreenState extends ConsumerState<ReplayScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: _baseMs))
    ..addStatusListener((_) {
      if (mounted) setState(() {});
    });
  int _speed = 1;
  String _ratio = '9:16';
  bool _started = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _autoStart() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _ctrl.value = 1; // Giảm chuyển động: hiện toàn tuyến, người dùng tự bấm Play
      } else {
        _ctrl.forward();
      }
    });
  }

  void _togglePlay() {
    if (_ctrl.isAnimating) {
      _ctrl.stop();
    } else {
      if (_ctrl.value >= 1) _ctrl.value = 0;
      _ctrl.forward();
    }
    setState(() {});
  }

  void _setSpeed(int s) {
    setState(() => _speed = s);
    _ctrl.duration = Duration(milliseconds: _baseMs ~/ s);
    if (_ctrl.isAnimating) _ctrl.forward(); // tiếp tục từ vị trí hiện tại với tốc độ mới
  }

  Future<void> _export() async {
    final wasPlaying = _ctrl.isAnimating;
    _ctrl.stop();
    final done = await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => _ExportDialog(ratio: _ratio));
    if (!mounted) return;
    if (done == true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Đã lưu video ${_ratio == '9:16' ? '9:16 Dọc' : '1:1 Vuông'} vào Thư viện ảnh (mô phỏng) · có watermark con dấu Stampa'),
      ));
    }
    if (wasPlaying) _ctrl.forward();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/map');

  @override
  Widget build(BuildContext context) {
    // Luôn nền tối cho màn phát lại (giống trình xem video), dù app ở Light.
    return Theme(
      data: AppTheme.dark(),
      child: Builder(builder: (context) {
        final c = context.sc;
        final trip = ref.watch(tripProvider(widget.tripId));
        return Scaffold(
          backgroundColor: c.canvas,
          body: SafeArea(
            child: trip.when(
              loading: () => const SkeletonDetail(heroHeight: 420, rows: 1),
              error: (e, _) => Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Không tải được chuyến đi', style: context.tt.titleMedium),
                  const SizedBox(height: Space.md),
                  OutlinedButton(onPressed: _close, child: const Text('Quay lại')),
                ]),
              ),
              data: (t) {
                _autoStart();
                final clusters = tripClusters(t);
                return AnimatedBuilder(animation: _ctrl, builder: (context, _) => _body(context, t, clusters));
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _body(BuildContext context, Trip t, List<TripCluster> clusters) {
    final c = context.sc;
    final v = _ctrl.value;
    final playing = _ctrl.isAnimating;
    final dayIdx = t.dayDetails.isEmpty ? 0 : (v * t.dayDetails.length).floor().clamp(0, t.dayDetails.length - 1);

    return Column(children: [
      // Thanh trên
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.screen, Space.sm),
        child: Row(children: [
          IconButton(onPressed: _close, tooltip: 'Đóng', icon: const Icon(Icons.close)),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium),
              Text('${dmy(t.startedAt)} – ${dmy(t.endedAt)} · ${t.days} ngày', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
            ]),
          ),
        ]),
      ),
      // Khung xem trước theo tỷ lệ xuất
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.screen),
          child: Center(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
              child: AspectRatio(
                key: ValueKey(_ratio),
                aspectRatio: _ratio == '9:16' ? 9 / 16 : 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.card),
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border.all(color: c.borderSubtle), borderRadius: BorderRadius.circular(Radii.card)),
                    child: _ReplayFrame(trip: t, clusters: clusters, progress: v, day: t.dayDetails.isEmpty ? null : t.dayDetails[dayIdx].day),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      // Thanh điều khiển dưới
      Container(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.md),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            IconButton.filled(
              onPressed: _togglePlay,
              tooltip: playing ? 'Tạm dừng' : 'Phát',
              style: IconButton.styleFrom(backgroundColor: StampaColors.forestStamp, foregroundColor: c.textPrimary, minimumSize: const Size(52, 52)),
              icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
            ),
            Expanded(
              child: Semantics(
                label: 'Tiến độ phát lại',
                child: Slider(
                  value: v,
                  activeColor: c.brandAccent,
                  inactiveColor: c.unvisited,
                  onChanged: (x) {
                    _ctrl.stop();
                    _ctrl.value = x;
                  },
                ),
              ),
            ),
            Text('${(v * 100).round()}%', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
          ]),
          const SizedBox(height: Space.sm),
          Wrap(spacing: Space.md, runSpacing: Space.sm, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
            PillSegment<int>(values: const [1, 2], labels: const ['1×', '2×'], selected: _speed, onChanged: _setSpeed),
            PillSegment<String>(values: const ['9:16', '1:1'], labels: const ['9:16 Dọc', '1:1 Vuông'], selected: _ratio, onChanged: (r) => setState(() => _ratio = r)),
          ]),
          const SizedBox(height: Space.md),
          Row(children: [
            Expanded(child: FilledButton.icon(onPressed: _export, icon: const Icon(Icons.movie_creation_outlined), label: const Text('Xuất video'))),
            const SizedBox(width: Space.sm),
            Tooltip(
              message: 'Xuất video là tính năng Stampa Pro',
              child: OutlinedButton.icon(
                onPressed: () => context.push('/pro'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14)),
                icon: Icon(Icons.workspace_premium_outlined, size: 18, color: c.brandAccent),
                label: const Text('Pro'),
              ),
            ),
          ]),
          const SizedBox(height: Space.sm),
          Text('Video gắn watermark con dấu Stampa · tính năng Pro', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
        ]),
      ),
    ]);
  }
}

/// Phép chiếu giống RouteMap (bản đồ giả) để đặt ảnh bật lên đúng vị trí cụm.
Offset Function(LatLng) _projector(List<LatLng> pts, Size s, double pad) {
  if (pts.isEmpty) pts = const [LatLng(10, 105), LatLng(12, 108)];
  final minLat = pts.map((e) => e.lat).reduce(math.min), maxLat = pts.map((e) => e.lat).reduce(math.max);
  final minLng = pts.map((e) => e.lng).reduce(math.min), maxLng = pts.map((e) => e.lng).reduce(math.max);
  final spanLat = math.max(maxLat - minLat, .02), spanLng = math.max(maxLng - minLng, .02);
  final scale = math.min((s.width - pad * 2) / spanLng, (s.height - pad * 2) / spanLat);
  final ox = (s.width - spanLng * scale) / 2, oy = (s.height - spanLat * scale) / 2;
  return (p) => Offset(ox + (p.lng - minLng) * scale, oy + (maxLat - p.lat) * scale);
}

class _ReplayFrame extends StatelessWidget {
  const _ReplayFrame({required this.trip, required this.clusters, required this.progress, required this.day});
  final Trip trip;
  final List<TripCluster> clusters;
  final double progress;
  final int? day;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final route = trip.route;
    final n = route.length;
    final head = n == 0 ? null : route[(math.max(2, (n * progress).round()) - 1).clamp(0, n - 1)];
    final passed = [for (var i = 0; i < clusters.length; i++) if (clusters[i].t <= progress + 1e-6) i];
    int? active;
    if (passed.isNotEmpty && progress - clusters[passed.last].t < .12) active = passed.last;

    return LayoutBuilder(builder: (context, box) {
      final proj = _projector([...route, for (final i in passed) clusters[i].pos, ?head], box.biggest, _mapPad);
      return Stack(children: [
        Positioned.fill(
          child: RouteMap(
            routes: [route],
            clusters: [for (final i in passed) (pos: clusters[i].pos, count: clusters[i].count, seed: clusters[i].seed)],
            current: head,
            padding: _mapPad,
            progress: progress,
            selectedCluster: active == null ? null : passed.indexOf(active),
          ),
        ),
        // Số km tăng dần
        Positioned(
          left: Space.lg,
          top: Space.lg,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
            decoration: BoxDecoration(color: c.scrim, borderRadius: BorderRadius.circular(Radii.tile)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: fmtDec(trip.distanceKm * progress), style: context.tt.displayMedium?.copyWith(color: Colors.white)),
                  TextSpan(text: ' km', style: context.tt.labelMedium?.copyWith(color: Colors.white70)),
                ]),
                semanticsLabel: '${fmtDec(trip.distanceKm * progress)} ki lô mét',
              ),
              if (day != null) Text('Ngày $day', style: context.tt.labelMedium?.copyWith(color: Colors.white70, fontFeatures: _tab)),
            ]),
          ),
        ),
        // Watermark con dấu Stampa (xem trước)
        Positioned(
          right: Space.md,
          bottom: Space.md,
          child: Opacity(
            opacity: .85,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(Radii.small), border: Border.all(color: Colors.white54, width: 1.5)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.approval_outlined, size: 14, color: Colors.white),
                const SizedBox(width: 4),
                Text('STAMPA', style: context.tt.labelSmall?.copyWith(color: Colors.white, letterSpacing: 2)),
              ]),
            ),
          ),
        ),
        // Ảnh bật lên tại cụm vừa đi qua
        if (active != null)
          Builder(builder: (context) {
            final cl = clusters[active!];
            final o = proj(cl.pos);
            const w = 132.0, hgt = 124.0;
            final left = (o.dx - w / 2).clamp(Space.sm, math.max(Space.sm, box.maxWidth - w - Space.sm)).toDouble();
            final above = o.dy - 34 - hgt;
            final top = (above >= Space.sm ? above : o.dy + 34).clamp(Space.sm, math.max(Space.sm, box.maxHeight - hgt - Space.sm)).toDouble();
            return Positioned(
              left: left,
              top: top,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(active),
                tween: Tween(begin: .6, end: 1),
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                builder: (_, s, child) => Transform.scale(scale: s, alignment: Alignment.bottomCenter, child: Opacity(opacity: s.clamp(0, 1).toDouble(), child: child)),
                child: Container(
                  width: w,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    borderRadius: BorderRadius.circular(Radii.tile),
                    boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x66000000))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    PhotoBox(seed: cl.seed, path: cl.photos.firstOrNull?.path, url: cl.photos.firstOrNull?.url, height: 76, width: w - 12, radius: Radii.small),
                    const SizedBox(height: 6),
                    Text(cl.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            );
          }),
      ]);
    });
  }
}

/// Mock tiến trình xuất video.
class _ExportDialog extends StatefulWidget {
  const _ExportDialog({required this.ratio});
  final String ratio;
  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _p = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) Navigator.pop(context, true);
    })
    ..forward();

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return AlertDialog(
      backgroundColor: c.surface,
      title: const Text('Đang xuất video'),
      content: AnimatedBuilder(
        animation: _p,
        builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Tỷ lệ ${widget.ratio == '9:16' ? '9:16 Dọc' : '1:1 Vuông'} · gắn watermark con dấu Stampa', style: context.tt.bodyMedium),
          const SizedBox(height: Space.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: LinearProgressIndicator(value: _p.value, minHeight: 6, color: c.brandAccent, backgroundColor: c.unvisited),
          ),
          const SizedBox(height: Space.sm),
          Text('${(_p.value * 100).round()}%', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ'))],
    );
  }
}
