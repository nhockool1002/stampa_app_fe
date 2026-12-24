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
import '../../widgets/stamp_view.dart';
import 'past_visit.dart';

enum _Filter { all, stamped, unvisited }

enum _ViewMode { stamp, photo }

/// SCR-04 — Lưới Con dấu (Tỉnh).
class StampGridScreen extends ConsumerStatefulWidget {
  const StampGridScreen({super.key});

  @override
  ConsumerState<StampGridScreen> createState() => _StampGridScreenState();
}

class _StampGridScreenState extends ConsumerState<StampGridScreen> {
  _Filter _filter = _Filter.all;
  String? _region;
  _ViewMode _mode = _ViewMode.stamp;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final dests = ref.watch(destinationsProvider('VN'));
    final stamps = ref.watch(myStampsProvider);
    final regions = ref.watch(vnRegionsProvider);
    final loading = dests.isLoading || stamps.isLoading || regions.isLoading;

    final all = dests.value ?? const <Destination>[];
    final mine = {for (final s in stamps.value ?? const <MyStamp>[]) s.slug: s};
    final regs = regions.value ?? const <VnRegion>[];
    final regionOf = {for (final r in regs) for (final p in r.provinces) p.slug: r.code};

    final byRegion = all.where((d) => _region == null || regionOf[d.slug] == _region).toList();
    final stampedN = byRegion.where((d) => mine.containsKey(d.slug)).length;
    final shown = byRegion.where((d) => switch (_filter) {
          _Filter.all => true,
          _Filter.stamped => mine.containsKey(d.slug),
          _Filter.unvisited => !mine.containsKey(d.slug),
        }).toList()
      ..sort((a, b) {
        final sa = mine[a.slug], sb = mine[b.slug];
        if (sa != null && sb != null) return sb.stampedAt.compareTo(sa.stampedAt);
        if (sa != null) return -1;
        if (sb != null) return 1;
        return a.name.compareTo(b.name);
      });

    return Scaffold(
      backgroundColor: c.canvas,
      appBar: AppBar(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        title: Text('Bộ sưu tập ${all.length} tỉnh', style: context.tt.titleMedium),
      ),
      body: loading
          ? const SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: SkeletonStampGrid(count: 12))
          : CustomScrollView(slivers: [
              SliverToBoxAdapter(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    height: 44,
                    child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: Space.screen), children: [
                      _chip('Tất cả (${byRegion.length})', _filter == _Filter.all, () => setState(() => _filter = _Filter.all), Icons.apps),
                      _chip('Đã đóng dấu ($stampedN)', _filter == _Filter.stamped, () => setState(() => _filter = _Filter.stamped), Icons.approval_outlined),
                      _chip('Chưa đến (${byRegion.length - stampedN})', _filter == _Filter.unvisited, () => setState(() => _filter = _Filter.unvisited),
                          Icons.radio_button_unchecked),
                    ]),
                  ),
                  const SizedBox(height: Space.sm),
                  SizedBox(
                    height: 44,
                    child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: Space.screen), children: [
                      _chip('Mọi vùng', _region == null, () => setState(() => _region = null), Icons.public, color: c.textSecondary),
                      for (final r in regs)
                        _chip(r.name, _region == r.code, () => setState(() => _region = _region == r.code ? null : r.code), Icons.circle,
                            color: RegionColors.forVnRegion(r.code)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.md),
                    child: PillSegment<_ViewMode>(
                      values: const [_ViewMode.stamp, _ViewMode.photo],
                      labels: const ['Con dấu', 'Ảnh đại diện'],
                      selected: _mode,
                      onChanged: (v) => setState(() => _mode = v),
                    ),
                  ),
                ]),
              ),
              if (shown.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    title: _filter == _Filter.stamped ? 'Chưa có con dấu nào ở vùng này' : 'Bạn đã đến hết rồi!',
                    message: _filter == _Filter.stamped ? 'Lên đường thôi — con dấu đầu tiên đang chờ bạn.' : null,
                    icon: Icons.approval_outlined,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxxl),
                  sliver: SliverGrid.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, mainAxisSpacing: Space.md, crossAxisSpacing: Space.md, childAspectRatio: .74),
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final d = shown[i];
                      final s = mine[d.slug];
                      return _StampTile(
                        dest: d,
                        stamp: s,
                        photo: _mode == _ViewMode.photo,
                        onTap: () => s == null ? context.push('/destination/${d.slug}') : _showStampDetail(context, d),
                      );
                    },
                  ),
                ),
            ]),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, IconData icon, {Color? color}) => Padding(
        padding: const EdgeInsets.only(right: Space.sm),
        child: Center(child: TopicChip(label: label, selected: selected, onTap: onTap, icon: icon, color: color ?? context.sc.brandAccent)),
      );
}

/// Stamp Grid Tile §4.3.
class _StampTile extends StatelessWidget {
  const _StampTile({required this.dest, required this.stamp, required this.photo, required this.onTap});
  final Destination dest;
  final MyStamp? stamp;
  final bool photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final visited = stamp != null;
    const ink = StampaColors.light; // chữ trên nền giấy — dùng bảng màu Giấy Hộ chiếu ở cả 2 mode
    final art = photo
        ? Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: visited ? StampaColors.forestStamp : c.textSecondary.withValues(alpha: .5), width: 2),
              ),
              padding: const EdgeInsets.all(3),
              child: Opacity(
                opacity: visited ? 1 : .3,
                child: ClipOval(child: PhotoBox(seed: dest.slug.hashCode, url: stamp?.coverUrl, grayscale: !visited, radius: 999)),
              ),
            ),
          )
        : visited
            ? StampView(onPaper: true, country: 'VN', slug: dest.slug, frame: stamp!.frame, date: stamp!.stampedAt)
            : Opacity(
                opacity: .3 / .35, // StampView đã giảm 35% → tổng ≈ 30%
                child: StampView(onPaper: true, country: 'VN', slug: dest.slug, frame: dest.recommendedFrame, look: StampLook.unvisited),
              );
    return Semantics(
      button: true,
      label: visited ? '${dest.name}, đã đóng dấu ngày ${dmy(stamp!.stampedAt)}' : '${dest.name}, chưa đến',
      excludeSemantics: true,
      child: Material(
        color: visited ? StampaColors.paper : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.tile),
          side: BorderSide(color: visited ? StampaColors.forestStamp.withValues(alpha: context.isDark ? .18 : .28) : c.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
            child: Column(children: [
              Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: art))),
              const SizedBox(height: 4),
              Text(dest.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.tt.labelMedium?.copyWith(color: visited ? ink.textPrimary : c.textSecondary, fontWeight: FontWeight.w600)),
              Text(visited ? stampDate(stamp!.stampedAt) : 'Chưa đến',
                  maxLines: 1,
                  style: context.tt.labelSmall?.copyWith(
                      color: visited ? ink.textSecondary : c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()], letterSpacing: .4)),
            ]),
          ),
        ),
      ),
    );
  }
}

const _frames = [('C', 'Tròn'), ('R', 'Chữ nhật'), ('O', 'Oval'), ('G', 'Bát giác')];

String _methodLabel(String m) => switch (m) {
      'gps_auto' => 'Tự động bằng GPS',
      'manual' || 'manual_checkin' => 'Đóng dấu thủ công',
      'past_visit' => 'Đã đi trước đây',
      'guest_import' => 'Đóng ở chế độ khách',
      'photo' || 'photo_import' => 'Từ ảnh có vị trí',
      _ => m,
    };

/// Chi tiết con dấu đã đóng: ngày, cách đóng, chọn khuôn, các chuyến tại tỉnh.
void _showStampDetail(BuildContext context, Destination d) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.sc.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .72,
      minChildSize: .4,
      maxChildSize: .92,
      builder: (context, scroll) => _StampDetailSheet(dest: d, scroll: scroll),
    ),
  );
}

class _StampDetailSheet extends ConsumerStatefulWidget {
  const _StampDetailSheet({required this.dest, required this.scroll});
  final Destination dest;
  final ScrollController scroll;

  @override
  ConsumerState<_StampDetailSheet> createState() => _StampDetailSheetState();
}

class _StampDetailSheetState extends ConsumerState<_StampDetailSheet> {
  bool _showTrips = false;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final d = widget.dest;
    final s = (ref.watch(myStampsProvider).value ?? const <MyStamp>[]).where((e) => e.slug == d.slug).firstOrNull;
    if (s == null) return const SizedBox(height: 200);
    final trips = (ref.watch(myTripsProvider).value ?? const <Trip>[]).where((t) => t.stamps.contains(d.slug)).toList();
    // GET_STAMP_DETAIL: chuyến gắn với con dấu — bổ sung khi danh sách trên máy không có. Lỗi thì giữ dữ liệu sẵn có.
    final detailAsync = ref.watch(stampDetailProvider(d.slug));
    final detail = detailAsync.value;
    final more = [for (final t in detail?.trips ?? const <({String id, String title, DateTime? startedAt, int days, double distanceKm, String? coverUrl})>[]) if (!trips.any((x) => x.id == t.id)) t];
    final count = trips.isNotEmpty || more.isNotEmpty ? trips.length + more.length : s.tripsCount;
    return ListView(controller: widget.scroll, padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.xxxl), children: [
      Center(
        child: Container(width: 36, height: 4, decoration: BoxDecoration(color: c.borderSubtle, borderRadius: BorderRadius.circular(Radii.pill))),
      ),
      const SizedBox(height: Space.lg),
      Container(
        height: 200,
        decoration: BoxDecoration(color: StampaColors.paper, borderRadius: BorderRadius.circular(Radii.card)),
        padding: const EdgeInsets.all(Space.lg),
        child: Center(child: StampView(onPaper: true, country: 'VN', slug: d.slug, frame: s.frame, date: s.stampedAt, size: 168)),
      ),
      const SizedBox(height: Space.lg),
      Text(d.name, style: context.tt.headlineMedium),
      const SizedBox(height: 2),
      Text(d.landmarkVi, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
      const SizedBox(height: Space.lg),
      _InfoRow(icon: Icons.event_outlined, label: 'Ngày đóng dấu', value: '${stampDate(s.stampedAt)} · ${dmy(s.stampedAt)}'),
      _InfoRow(icon: Icons.gps_fixed, label: 'Cách đóng', value: _methodLabel(detail?.method.isNotEmpty == true ? detail!.method : s.method)),
      _InfoRow(icon: Icons.luggage_outlined, label: 'Số chuyến', value: '$count chuyến'),
      if (s.dateEditable)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(onPressed: () => editStampDate(context, ref, s, d.name), icon: const Icon(Icons.edit_calendar_outlined, size: 18), label: const Text('Sửa ngày')),
        ),
      const SizedBox(height: Space.lg),
      Text('Khuôn con dấu', style: context.tt.titleMedium),
      const SizedBox(height: Space.sm),
      Row(children: [
        for (final f in _frames)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                selected: s.frame == f.$1,
                button: true,
                label: 'Khuôn ${f.$2}',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(Radii.tile),
                  onTap: () => ref.read(myStampsProvider.notifier).setFrame(d.slug, f.$1),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: StampaColors.paper,
                      borderRadius: BorderRadius.circular(Radii.tile),
                      border: Border.all(color: s.frame == f.$1 ? c.brandAccent : c.borderSubtle, width: s.frame == f.$1 ? 2 : 1),
                    ),
                    child: Column(children: [
                      AspectRatio(aspectRatio: 1, child: StampView(onPaper: true, country: 'VN', slug: d.slug, frame: f.$1, date: s.stampedAt)),
                      const SizedBox(height: 2),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        if (s.frame == f.$1) const Icon(Icons.check_circle, size: 12, color: StampaColors.forestStamp),
                        if (s.frame == f.$1) const SizedBox(width: 2),
                        Flexible(
                          child: Text(f.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.tt.labelSmall?.copyWith(color: StampaColors.light.textPrimary)),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]),
      const SizedBox(height: Space.xl),
      SizedBox(
        height: 48,
        child: OutlinedButton.icon(
          onPressed: () => setState(() => _showTrips = !_showTrips),
          icon: Icon(_showTrips ? Icons.expand_less : Icons.route_outlined),
          label: Text(_showTrips ? 'Ẩn các chuyến' : 'Xem các chuyến tại ${d.name}'),
        ),
      ),
      if (_showTrips) ...[
        const SizedBox(height: Space.md),
        if (trips.isEmpty && detailAsync.isLoading)
          const SkeletonList(count: 2, padding: EdgeInsets.zero)
        else if (trips.isEmpty && more.isEmpty)
          Text('Chưa có hành trình nào được ghi tại đây.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary))
        else ...[
          for (final t in more)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: SizedBox.square(dimension: 48, child: PhotoBox(seed: seedOf(t.id), url: t.coverUrl, radius: Radii.small)),
              title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${fmtInt(t.distanceKm)} km · ${t.days} ngày${t.startedAt == null ? '' : ' · ${dmy(t.startedAt!)}'}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
              trailing: Icon(Icons.chevron_right, color: c.textSecondary),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/trip/${t.id}');
              },
            ),
          for (final t in trips)
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: SizedBox.square(dimension: 48, child: PhotoBox(seed: t.coverSeed, url: t.coverUrl, radius: Radii.small)),
              title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${fmtInt(t.distanceKm)} km · ${t.days} ngày · ${dmy(t.startedAt)}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
              trailing: Icon(Icons.chevron_right, color: c.textSecondary),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/trip/${t.id}');
              },
            ),
        ],
      ],
      const SizedBox(height: Space.sm),
      TextButton(
        onPressed: () {
          Navigator.of(context).pop();
          context.push('/destination/${d.slug}');
        },
        child: Text('Mở trang ${d.name}'),
      ),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
        onPressed: () async {
          final nav = Navigator.of(context);
          if (await deleteStamp(context, ref, d.slug, d.name)) nav.pop();
        },
        child: const Text('Xoá con dấu'),
      ),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 18, color: c.textSecondary),
        const SizedBox(width: Space.sm),
        Text(label, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
        const SizedBox(width: Space.md),
        Expanded(
          child: Text(value, textAlign: TextAlign.right, style: context.tt.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ),
      ]),
    );
  }
}
