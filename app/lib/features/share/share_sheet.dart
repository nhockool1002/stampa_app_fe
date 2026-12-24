import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/trip_actions.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/route_map.dart';
import '../../widgets/stamp_view.dart';

/// SCR-17 — Chia sẻ mạng xã hội (9:16 & 1:1). [stampSlug] khi chia sẻ con dấu mới, [tripId] khi chia sẻ hành trình.
Future<void> showShareSheet(BuildContext context, {String? stampSlug, String? tripId}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FractionallySizedBox(heightFactor: .92, child: _ShareSheet(stampSlug: stampSlug, tripId: tripId)),
  );
}

enum _Ratio { story, post }

enum _Template { paper, night, photo }

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({this.stampSlug, this.tripId});
  final String? stampSlug, tripId;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  _Ratio _ratio = _Ratio.story;
  _Template _tpl = _Template.paper;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    // ScaffoldMessenger riêng để SnackBar hiện trên sheet (không bị lớp modal che).
    return ScaffoldMessenger(
      child: Builder(builder: (context) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.card)),
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            child: Column(children: [
              const SizedBox(height: Space.md),
              Container(width: 36, height: 4, decoration: BoxDecoration(color: c.borderSubtle, borderRadius: BorderRadius.circular(Radii.pill))),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.sm, 0),
                child: Row(children: [
                  Expanded(child: Text('Chia sẻ', style: context.tt.headlineMedium)),
                  IconButton(tooltip: 'Đóng', onPressed: () => Navigator.of(context).pop(), icon: Icon(Icons.close, color: c.textSecondary)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PillSegment<_Ratio>(
                    values: const [_Ratio.story, _Ratio.post],
                    labels: const ['9:16 Story', '1:1 Post'],
                    selected: _ratio,
                    onChanged: (v) => setState(() => _ratio = v),
                  ),
                ),
              ),
              const SizedBox(height: Space.lg),
              // Khung xem trước trực tiếp.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
                      child: AspectRatio(
                        key: ValueKey('$_ratio$_tpl'),
                        aspectRatio: _ratio == _Ratio.story ? 9 / 16 : 1,
                        child: Semantics(
                          image: true,
                          label: 'Xem trước thẻ chia sẻ ${_ratio == _Ratio.story ? '9:16' : '1:1'}',
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(Radii.tile),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: context.isDark ? .4 : .12), blurRadius: 24, offset: const Offset(0, 8))],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(Radii.tile),
                              child: FittedBox(
                                child: SizedBox(
                                  width: 360,
                                  height: _ratio == _Ratio.story ? 640 : 360,
                                  child: _ShareCard(stampSlug: widget.stampSlug, tripId: widget.tripId, tpl: _tpl, story: _ratio == _Ratio.story),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.lg),
              // 3 mẫu nền.
              SizedBox(
                height: 44,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: Space.screen), children: [
                  for (final t in _Template.values)
                    Padding(
                      padding: const EdgeInsets.only(right: Space.sm),
                      child: Center(
                        child: TopicChip(
                          label: switch (t) { _Template.paper => 'Giấy Hộ chiếu', _Template.night => 'Night Atlas', _Template.photo => 'Ảnh chuyến đi' },
                          icon: switch (t) { _Template.paper => Icons.menu_book_outlined, _Template.night => Icons.dark_mode_outlined, _Template.photo => Icons.photo_outlined },
                          color: c.brandAccent,
                          selected: _tpl == t,
                          onTap: () => setState(() => _tpl = t),
                        ),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: Space.lg),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
                child: Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: StampaColors.forestStamp, foregroundColor: StampaColors.dark.textPrimary, shape: const StadiumBorder()),
                        onPressed: () => _mock(context, 'Đã lưu ảnh vào thư viện (giả lập)', 'save_image'),
                        icon: const Icon(Icons.download_outlined, size: 20),
                        label: const Text('Lưu ảnh'),
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  _SocialButton(label: 'Instagram', icon: Icons.camera_alt_outlined, onTap: () => _mock(context, 'Mở Instagram ${_ratio == _Ratio.story ? 'Story' : 'Post'} (giả lập)', 'instagram')),
                  _SocialButton(label: 'Facebook', icon: Icons.facebook, onTap: () => _mock(context, 'Mở Facebook (giả lập)', 'facebook')),
                  _SocialButton(label: 'TikTok', icon: Icons.music_note_outlined, onTap: () => _mock(context, 'Mở TikTok (giả lập)', 'tiktok')),
                ]),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ]),
          ),
        );
      }),
    );
  }

  /// LOG_SHARE_EVENT — thống kê chia sẻ (gửi nền, lỗi bỏ qua).
  Future<void> _logShare(String channel) async {
    try {
      final repo = ref.read(repoProvider);
      final body = {
        'source': widget.stampSlug != null ? 'stamp_unlock' : (widget.tripId != null ? 'trip' : 'passport'),
        'format': _ratio == _Ratio.story ? 'story_9_16' : 'post_1_1',
        'template': switch (_tpl) { _Template.paper => 'paper', _Template.night => 'night_atlas', _Template.photo => 'photo_overlay' },
        'channel': channel,
        'destination_slug': ?widget.stampSlug,
      };
      final trip = widget.tripId == null ? null : await serverTripId(ref.read(offlineStoreProvider), widget.tripId!); // chuyến ghi trên máy có id riêng
      await repo.send('LOG_SHARE_EVENT', {...body, 'trip_id': ?trip});
    } catch (_) {}
  }

  void _mock(BuildContext context, String msg, String channel) {
    if (ref.read(useApiProvider) && (ref.read(authProvider).value?.signedIn ?? false)) unawaited(_logShare(channel));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.only(left: Space.xs),
      child: IconButton(
        tooltip: 'Chia sẻ $label',
        style: IconButton.styleFrom(
          backgroundColor: c.surfaceElevated,
          side: BorderSide(color: c.borderSubtle),
          minimumSize: const Size(48, 48),
        ),
        onPressed: onTap,
        icon: Icon(icon, color: c.textPrimary),
      ),
    );
  }
}

/// Social Share Card §4.11 — canvas logic 360×640 (9:16) / 360×360 (1:1), lề an toàn ~27 (≈80px/1080).
class _ShareCard extends ConsumerWidget {
  const _ShareCard({required this.stampSlug, required this.tripId, required this.tpl, required this.story});
  final String? stampSlug, tripId;
  final _Template tpl;
  final bool story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = tripId == null ? null : ref.watch(tripProvider(tripId!)).value;
    final dests = ref.watch(destinationsProvider('VN')).value ?? const <Destination>[];
    final stamps = ref.watch(myStampsProvider).value ?? const <MyStamp>[];
    final summary = ref.watch(passportSummaryProvider(false)).value;

    final fg = switch (tpl) { _Template.paper => StampaColors.light.textPrimary, _Template.night => StampaColors.dark.textPrimary, _Template.photo => Colors.white };
    final fg2 = switch (tpl) {
      _Template.paper => StampaColors.light.textSecondary,
      _Template.night => StampaColors.dark.textSecondary,
      _Template.photo => Colors.white.withValues(alpha: .8)
    };
    final accent = switch (tpl) { _Template.paper => StampaColors.forestStamp, _Template.night => StampaColors.mintTrail, _Template.photo => Colors.white };

    // Nội dung chính: con dấu mới / tuyến đường / hộ chiếu tổng.
    late final Widget hero;
    late final String title;
    late final List<(String, String)> stats;
    final total = dests.length;
    if (stampSlug != null) {
      final d = dests.where((e) => e.slug == stampSlug).firstOrNull;
      final s = stamps.where((e) => e.slug == stampSlug).firstOrNull;
      title = 'Đã đóng dấu ${d?.name ?? stampSlug}';
      hero = _onPaperIfNeeded(
        StampView(onPaper: true, country: 'VN', slug: stampSlug!, frame: s?.frame ?? d?.recommendedFrame ?? 'C', date: s?.stampedAt ?? DateTime.now()),
      );
      stats = [
        ('${stamps.length}/$total', 'tỉnh'),
        ('${total == 0 ? 0 : (stamps.length * 100 / total).round()}%', 'Việt Nam'),
        if (summary != null) ('${fmtInt(summary.distanceKm)} km', 'đã đi'),
      ];
    } else if (tripId != null) {
      title = trip?.title ?? 'Hành trình';
      hero = trip == null
          ? const Skeleton(child: SkelBox(radius: Radii.card))
          : LayoutBuilder(builder: (_, box) => MiniRoute(trip.route, color: accent, size: box.biggest));
      stats = trip == null
          ? const []
          : [
              ('${fmtInt(trip.distanceKm)} km', 'quãng đường'),
              ('${trip.days} ngày', fmtDuration(trip.movingSeconds)),
              ('${trip.stamps.length}', 'con dấu'),
            ];
    } else {
      title = 'Hộ chiếu Việt Nam của tôi';
      hero = _onPaperIfNeeded(const StampView(onPaper: true, country: 'VN', slug: '_country'));
      stats = [
        ('${stamps.length}/$total', 'tỉnh'),
        ('${total == 0 ? 0 : (stamps.length * 100 / total).round()}%', 'Việt Nam'),
        if (summary != null) ('${fmtInt(summary.distanceKm)} km', 'đã đi'),
      ];
    }

    final bg = switch (tpl) {
      _Template.paper => const ColoredBox(color: StampaColors.paper),
      _Template.night => const ColoredBox(color: StampaColors.nightAtlas),
      _Template.photo => Stack(fit: StackFit.expand, children: [
          PhotoBox(seed: trip?.coverSeed ?? (stampSlug ?? 'stampa').hashCode, url: trip?.coverUrl, radius: 0),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: .25), Colors.black.withValues(alpha: .55)],
              ),
            ),
          ),
        ]),
    };

    return Stack(fit: StackFit.expand, children: [
      bg,
      if (tpl == _Template.paper)
        Padding(
          padding: const EdgeInsets.all(12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: StampaColors.forestStamp.withValues(alpha: .25)),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      Padding(
        padding: EdgeInsets.fromLTRB(27, story ? 48 : 24, 27, story ? 32 : 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('STAMPA · E-PASSPORT', style: TextStyle(color: fg2, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: story ? 24 : 18, fontWeight: FontWeight.w700, height: 1.3)),
          SizedBox(height: story ? 24 : 8),
          Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: hero))),
          SizedBox(height: story ? 24 : 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final s in stats)
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(s.$1,
                        style: TextStyle(
                            color: accent, fontSize: story ? 30 : 22, fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
                  ),
                  Text(s.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg2, fontSize: 11, fontWeight: FontWeight.w500)),
                ]),
              ),
            const SizedBox(width: 8),
            _Watermark(color: accent, size: story ? 56 : 44),
          ]),
        ]),
      ),
    ]);
  }

  /// Trên nền tối/ảnh, đặt con dấu trên một mảnh giấy để mực nổi bật như đóng trên hộ chiếu.
  Widget _onPaperIfNeeded(Widget stamp) => tpl == _Template.paper
      ? stamp
      : Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(color: StampaColors.paper, shape: BoxShape.circle),
          child: stamp,
        );
}

/// Dấu tròn "STAMPA" ở góc dưới thẻ chia sẻ.
class _Watermark extends StatelessWidget {
  const _Watermark({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -.18,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: .8), width: 1.5)),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: .5), width: .8)),
            alignment: Alignment.center,
            child: Text('STAMPA', style: TextStyle(color: color, fontSize: size * .17, fontWeight: FontWeight.w800, letterSpacing: .6)),
          ),
        ),
      );
}
