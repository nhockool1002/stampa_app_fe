import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/byte_limit.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/province_set.dart';
import '../../data/providers.dart';
import '../../data/api/api_client.dart';
import '../../data/trip_actions.dart';
import '../activity/activity_screen.dart' show postComment;
import '../activity/comment_actions.dart';
import 'photo_picker.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stampa_map.dart';
import '../../widgets/stamp_view.dart';
import '../share/share_sheet.dart';
import 'map_screen.dart' show groupPhotosByPlace, tripClusters;

const _tab = [FontFeature.tabularFigures()];

/// SCR-10 Chi tiết Chuyến đi.
class TripDetailScreen extends ConsumerStatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});
  final String tripId;

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen> {
  String? _visibility; // null = theo dữ liệu chuyến
  final _comment = TextEditingController();
  final List<Comment> _mine = [];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  void _sendComment() {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    final me = ref.read(meProvider).value;
    final c = Comment('local_${_mine.length}', me?.displayName ?? 'Bạn', me?.avatarSeed ?? 1, text, DateTime.now(), avatar: me?.avatarUrl);
    setState(() {
      _mine.add(c);
      _comment.clear();
    });
    postComment(ref, widget.tripId, text).then((ok) {
      if (!mounted) return;
      if (!ok || ref.read(useApiProvider)) setState(() => _mine.remove(c));
      if (!ok) {
        _toast('Chưa gửi được bình luận. Thử lại sau nhé.');
      }
    });
    FocusScope.of(context).unfocus();
  }

  /// Chạy thao tác, báo lỗi bằng SnackBar. true = thành công.
  Future<bool> _run(Future<void> Function() f, String done) async {
    try {
      await f();
      if (mounted) _toast(done);
      return true;
    } catch (e) {
      if (mounted) _toast(e is ApiException ? e.message : 'Chưa thực hiện được. Thử lại sau.');
      return false;
    }
  }

  /// UPDATE_TRIP visibility — đổi ngay trên giao diện, hoàn tác nếu server từ chối.
  Future<void> _setVisibility(Trip t, String v) async {
    final before = _visibility;
    setState(() => _visibility = v);
    if (!ref.read(useApiProvider)) return _toast('Đã đổi quyền xem: ${_visLabel(v)}');
    final ok = await _run(() => ref.read(tripActionsProvider).update(t, visibility: v), 'Đã đổi quyền xem: ${_visLabel(v)}');
    if (!ok && mounted) setState(() => _visibility = before);
  }

  Future<void> _rename(Trip t) async {
    final ctrl = TextEditingController(text: t.title);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.sc.surface,
        title: const Text('Đổi tên chuyến đi'),
        content: TextField(controller: ctrl, autofocus: true, inputFormatters: const [ByteLimit(80)], onSubmitted: (s) => Navigator.pop(ctx, s)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Lưu')),
        ],
      ),
    );
    final title = v?.trim() ?? '';
    if (title.isEmpty || title == t.title) return;
    await _run(() => ref.read(tripActionsProvider).update(t, title: title), 'Đã đổi tên chuyến đi.');
  }

  Future<void> _delete(Trip t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.sc.surface,
        title: const Text('Xoá chuyến đi này?'),
        content: const Text('Tuyến đường, ảnh và bình luận của chuyến sẽ bị xoá vĩnh viễn, không khôi phục được. Con dấu đã nhận vẫn được giữ trong hộ chiếu.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final nav = GoRouter.of(context);
    if (await _run(() => ref.read(tripActionsProvider).delete(t), 'Đã xoá chuyến đi.')) nav.canPop() ? nav.pop() : nav.go('/map');
  }

  /// DELETE_TRIP_PHOTO
  Future<void> _deletePhoto(Trip t, Photo p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.sc.surface,
        title: const Text('Xoá ảnh khỏi chuyến đi?'),
        content: const Text('Ảnh gốc trong thư viện máy không bị ảnh hưởng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok == true) await _run(() => ref.read(tripActionsProvider).deletePhoto(t, p), 'Đã xoá ảnh.');
  }

  /// Bản demo không sửa được chuyến mẫu; chuyến tự ghi trên máy thì luôn sửa được.
  bool _canEdit(Trip t) => t.isMine && (ref.watch(useApiProvider) || t.isLocal);

  void _openFullMap(Trip t) {
    showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (ctx) {
        final c = ctx.sc;
        return Dialog.fullscreen(
          backgroundColor: c.canvas,
          child: Stack(children: [
            Positioned.fill(
              child: StampaMap(
                routes: t.parts, starts: [?t.route.firstOrNull],
                clusters: [for (final cl in tripClusters(t)) (pos: cl.pos, count: cl.count, seed: cl.seed)],
                insets: EdgeInsets.fromLTRB(48, MediaQuery.paddingOf(ctx).top + 64, 48, MediaQuery.paddingOf(ctx).bottom + 48),
                attributionInsets: EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, MediaQuery.paddingOf(ctx).bottom + 6),
              ),
            ),
            Positioned(
              left: Space.screen,
              top: MediaQuery.paddingOf(ctx).top + Space.sm,
              child: Material(
                color: c.surface,
                shape: CircleBorder(side: BorderSide(color: c.borderSubtle)),
                child: IconButton(tooltip: 'Đóng bản đồ', onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ),
            ),
          ]),
        );
      },
    );
  }

  void _importExif() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final c = ctx.sc;
        return AlertDialog(
          backgroundColor: c.surface,
          icon: Icon(Icons.photo_library_outlined, size: 36, color: c.brandAccent),
          title: const Text('Nhập ảnh cũ từ thư viện'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Stampa đọc dữ liệu EXIF (thời gian chụp và toạ độ GPS) trong ảnh để dựng lại tuyến đường, gom ảnh theo địa điểm và đóng dấu các tỉnh bạn đã qua.',
              style: ctx.tt.bodyMedium,
            ),
            const SizedBox(height: Space.md),
            Text('Ảnh không có toạ độ sẽ được xếp theo thời gian chụp. Dữ liệu EXIF chỉ xử lý trên máy và được xoá trước khi chia sẻ công khai.',
                style: ctx.tt.labelMedium?.copyWith(color: c.textSecondary)),
            const SizedBox(height: Space.md),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
              decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
              child: Text('Sắp ra mắt · Giai đoạn 2', style: ctx.tt.labelSmall?.copyWith(color: c.textSecondary)),
            ),
          ]),
          actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đã hiểu'))],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripProvider(widget.tripId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết chuyến đi'),
        actions: [
          IconButton(tooltip: 'Chia sẻ', onPressed: () => showShareSheet(context, tripId: widget.tripId), icon: const Icon(Icons.ios_share)),
          if (trip.value != null && _canEdit(trip.value!))
            PopupMenuButton<String>(
              tooltip: 'Tuỳ chọn chuyến đi',
              color: context.sc.surfaceElevated,
              onSelected: (v) => v == 'rename' ? _rename(trip.value!) : _delete(trip.value!),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Đổi tên'), contentPadding: EdgeInsets.zero)),
                PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Xoá chuyến đi'), contentPadding: EdgeInsets.zero)),
              ],
            ),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: AsyncView(trip, builder: _content, skeleton: const SkeletonDetail(heroHeight: 300), onRetry: () => ref.invalidate(tripProvider(widget.tripId))),
    );
  }

  Widget _content(Trip t) {
    final c = context.sc;
    final vis = _visibility ?? t.visibility;
    final catalog = ref.watch(provinceCatalogProvider).value;
    final names = {for (final d in catalog?.destinations ?? const <Destination>[]) d.slug: d.name};
    final stamps = ref.watch(myStampsProvider).value ?? const <MyStamp>[];
    // Chuyến đi không kèm mã bộ danh mục → hiểu là bộ mặc định rồi quy đổi sang bộ đang dùng.
    final tripStamps = {for (final s in t.stamps) catalog?.resolve(s, defaultProvinceSet) ?? s}.toList();
    final homeRadius = ref.watch(settingsProvider).homeRadius;

    return ListView(
      padding: EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.xxxl + MediaQuery.paddingOf(context).bottom),
      children: [
        // Bản đồ thu nhỏ — nhấn để mở rộng
        Semantics(
          button: true,
          label: 'Bản đồ tuyến đi, nhấn để mở rộng toàn màn hình',
          child: GestureDetector(
            onTap: () => _openFullMap(t),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.card),
              child: SizedBox(
                height: 200,
                child: Stack(children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: StampaMap(interactive: false, attributionInsets: const EdgeInsets.fromLTRB(6, 0, 56, 6), routes: t.parts, starts: [?t.route.firstOrNull], clusters: [for (final cl in tripClusters(t)) (pos: cl.pos, count: cl.count, seed: cl.seed)], padding: 36),
                    ),
                  ),
                  Positioned(
                    right: Space.md,
                    bottom: Space.md,
                    child: Container(
                      padding: const EdgeInsets.all(Space.sm),
                      decoration: BoxDecoration(color: c.surface.withValues(alpha: .92), shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
                      child: Icon(Icons.open_in_full, size: 18, color: c.textPrimary),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xl),
        Text(t.title, style: context.tt.headlineLarge),
        const SizedBox(height: Space.xs),
        Wrap(spacing: Space.sm, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text('${dmy(t.startedAt)} – ${dmy(t.endedAt)} · ${t.days} ngày', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
          _VisibilityBadge(vis),
        ]),
        const SizedBox(height: Space.xl),

        // Con dấu nhận trong chuyến
        if (tripStamps.isNotEmpty) ...[
          Text('Con dấu nhận trong chuyến', style: context.tt.titleMedium),
          const SizedBox(height: Space.md),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tripStamps.length,
              separatorBuilder: (_, _) => const SizedBox(width: Space.md),
              itemBuilder: (_, i) {
                final slug = tripStamps[i];
                MyStamp? mine;
                for (final s in stamps) {
                  if (s.slug == slug) mine = s;
                }
                return Semantics(
                  button: true,
                  label: 'Con dấu ${names[slug] ?? slug}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Radii.tile),
                    onTap: () => context.push('/destination/$slug'),
                    child: SizedBox(
                      width: 84,
                      child: Column(children: [
                        StampView(country: 'VN', slug: slug, frame: mine?.frame ?? 'C', date: mine?.stampedAt ?? t.startedAt, size: 80),
                        const SizedBox(height: Space.xs),
                        Text(names[slug] ?? slug, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: Space.xl),
        ],

        // Số liệu
        Row(children: [
          Expanded(child: StatTile(value: fmtDec(t.distanceKm), label: 'km', icon: Icons.route_outlined, highlight: true)),
          const SizedBox(width: Space.sm),
          Expanded(child: StatTile(value: fmtDuration(t.movingSeconds), label: 'Di chuyển', icon: Icons.timer_outlined)),
          const SizedBox(width: Space.sm),
          Expanded(child: StatTile(value: fmtInt(t.photosCount), label: 'Ảnh', icon: Icons.photo_outlined)),
        ]),
        const SizedBox(height: Space.lg),
        Row(children: [
          Expanded(
            child: FilledButton.icon(onPressed: () => context.push('/trip/${t.id}/replay'), icon: const Icon(Icons.play_arrow_rounded), label: const Text('Phát lại')),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: OutlinedButton.icon(onPressed: () => showShareSheet(context, tripId: t.id), icon: const Icon(Icons.ios_share, size: 20), label: const Text('Chia sẻ')),
          ),
        ]),
        const SizedBox(height: Space.xxl),

        // Day Timeline
        Text('Dòng thời gian', style: context.tt.headlineMedium),
        const SizedBox(height: Space.md),
        for (var i = 0; i < t.dayDetails.length; i++) _DayTimeline(day: t.dayDetails[i], last: i == t.dayDetails.length - 1, onPhotoLongPress: _canEdit(t) && ref.watch(useApiProvider) ? (p) => _deletePhoto(t, p) : null),
        const SizedBox(height: Space.sm),
        if (_canEdit(t) && ref.watch(useApiProvider)) ...[
          FilledButton.tonalIcon(
            onPressed: () => pickTripPhotos(context, ref, t.id, endedAt: t.endedAt),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Thêm ảnh vào chuyến'),
          ),
          if (t.photosCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text('Nhấn giữ một ảnh để xoá.', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            ),
          const SizedBox(height: Space.sm),
        ],
        if (t.isMine) OutlinedButton.icon(
          onPressed: _importExif,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Nhập ảnh cũ từ thư viện'),
        ),
        const SizedBox(height: Space.xxl),

        // Quyền riêng tư
        if (t.isMine) ...[
        Text('Ai có thể xem?', style: context.tt.headlineMedium),
        const SizedBox(height: Space.md),
        PillSegment<String>(
          values: const ['private', 'friends', 'public'],
          labels: const ['Chỉ mình tôi', 'Bạn bè', 'Công khai'],
          selected: vis,
          onChanged: (v) => v == vis ? null : _setVisibility(t, v),
        ),
        const SizedBox(height: Space.md),
        Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(vis == 'public' ? Icons.shield_outlined : Icons.lock_outline, size: 20, color: c.brandAccent),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                switch (vis) {
                  'public' => 'Khi công khai, Stampa tự động xoá dữ liệu EXIF nhạy cảm trong ảnh và ẩn tuyến trong bán kính ${fmtInt(homeRadius)} m quanh nhà bạn.',
                  'friends' => 'Chỉ bạn bè theo dõi lẫn nhau mới xem được chuyến đi này. EXIF nhạy cảm vẫn được xoá khỏi ảnh.',
                  _ => 'Chỉ bạn xem được chuyến đi này. Đây là mặc định cho mọi chuyến mới.',
                },
                style: context.tt.labelMedium?.copyWith(color: c.textSecondary),
              ),
            ),
          ]),
        ),
        const SizedBox(height: Space.xxl),
        ],

        // Bình luận
        _Comments(tripId: t.id, ownsTrip: t.isMine, extra: _mine, controller: _comment, onSend: _sendComment),
      ],
    );
  }
}

String _visLabel(String v) => switch (v) { 'public' => 'Công khai', 'friends' => 'Bạn bè', _ => 'Chỉ mình tôi' };

class _VisibilityBadge extends StatelessWidget {
  const _VisibilityBadge(this.vis);
  final String vis;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final icon = switch (vis) { 'public' => Icons.public, 'friends' => Icons.group_outlined, _ => Icons.lock_outline };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: c.textSecondary),
        const SizedBox(width: 4),
        Text(_visLabel(vis), style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
      ]),
    );
  }
}

class _DayTimeline extends StatelessWidget {
  const _DayTimeline({required this.day, required this.last, this.onPhotoLongPress});
  final void Function(Photo)? onPhotoLongPress;
  final TripDay day;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final groups = groupPhotosByPlace(day);
    return Stack(children: [
      // Đường dọc timeline
      if (!last) Positioned(left: 7, top: 18, bottom: 0, width: 2, child: ColoredBox(color: c.borderSubtle)),
      Padding(
        padding: const EdgeInsets.only(bottom: Space.xl),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 16,
            height: 16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.canvas, border: Border.all(color: c.brandAccent, width: 3)),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Ngày ${day.day} · ${dmy(day.date)}', style: context.tt.titleMedium?.copyWith(fontFeatures: _tab))),
                Text('${fmtDec(day.distanceKm)} km', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab)),
              ]),
              const SizedBox(height: Space.sm),
              if (day.places.isEmpty && day.photos.isNotEmpty) _PhotoGrid(photos: day.photos, onLongPress: onPhotoLongPress),
              for (var j = 0; j < day.places.length; j++) ...[
                _PlaceRow(id: day.places[j].id, name: day.places[j].name, at: day.places[j].at),
                if (groups.length > j && groups[j].isNotEmpty) ...[
                  const SizedBox(height: Space.xs),
                  _PhotoGrid(photos: groups[j], onLongPress: onPhotoLongPress),
                  const SizedBox(height: Space.sm),
                ],
              ],
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.id, required this.name, required this.at});
  final String id, name, at;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      button: true,
      label: '$name, lúc $at',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.small),
        onTap: () => context.push('/place/$id'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            SizedBox(width: 48, child: Text(at, style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: _tab))),
            Icon(Icons.place_outlined, size: 18, color: c.brandAccent),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(name, style: context.tt.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
            Icon(Icons.chevron_right, color: c.textSecondary),
          ]),
        ),
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos, this.onLongPress});
  final void Function(Photo)? onLongPress;
  final List<Photo> photos;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        const gap = Space.xs;
        final size = (box.maxWidth - gap * 2) / 3;
        final big = photos.length == 1;
        return Wrap(spacing: gap, runSpacing: gap, children: [
          for (final p in photos)
            Semantics(
              image: true,
              label: p.caption.isEmpty ? 'Ảnh' : p.caption,
              child: GestureDetector(
                onLongPress: onLongPress == null ? null : () => onLongPress!(p),
                child: PhotoBox(
                    seed: p.seed, path: p.path, url: p.url, width: big ? math.min(box.maxWidth, size * 2 + gap) : size, height: size, radius: Radii.small, label: big && p.caption.isNotEmpty ? p.caption : null),
              ),
            ),
        ]);
      });
}

class _Comments extends ConsumerWidget {
  const _Comments({required this.tripId, required this.ownsTrip, required this.extra, required this.controller, required this.onSend});
  final String tripId;
  final bool ownsTrip;
  final List<Comment> extra;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final async = ref.watch(commentsProvider(tripId));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Bình luận${async.hasValue ? ' (${async.value!.length + extra.length})' : ''}', style: context.tt.headlineMedium?.copyWith(fontFeatures: _tab)),
      const SizedBox(height: Space.md),
      AsyncView(async, skeleton: const SkeletonList(count: 2, circle: true, padding: EdgeInsets.zero), builder: (list) {
        final all = [...list, ...extra];
        if (all.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Text('Chưa có bình luận. Hãy là người đầu tiên!', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
          );
        }
        return Column(children: [
          for (final cm in all)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Avatar(seed: cm.seed, url: cm.avatar, name: cm.author, size: 36),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(cm.author, style: context.tt.labelMedium?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: Space.sm),
                      Text(ago(cm.at), style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                    ]),
                    const SizedBox(height: 2),
                    Text(cm.text, style: context.tt.bodyMedium),
                  ]),
                ),
                DeleteCommentButton(tripId: tripId, comment: cm, ownsTrip: ownsTrip),
              ]),
            ),
        ]);
      }),
      TextField(
        controller: controller,
        minLines: 1,
        maxLines: 4,
        inputFormatters: const [ByteLimit(500)],
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => onSend(),
        decoration: InputDecoration(
          hintText: 'Viết bình luận…',
          filled: true,
          fillColor: c.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: c.borderSubtle)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: c.borderSubtle)),
          suffixIcon: IconButton(tooltip: 'Gửi', onPressed: onSend, icon: Icon(Icons.send_rounded, color: c.brandAccent)),
        ),
      ),
    ]);
  }
}
