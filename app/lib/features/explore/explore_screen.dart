import 'dart:async';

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
import '../../widgets/trip_card.dart';

/// SCR-11 — Khám phá (Explore Hub).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _search = TextEditingController();
  String _query = '';
  Timer? _debounce;
  String? _topic;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final searching = _query.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: c.canvas,
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: SafeArea(
            bottom: false,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.md),
                    child: Text('Khám phá', style: context.tt.headlineLarge),
                  ),
                ),
                SliverToBoxAdapter(child: _searchField(context)),
                if (searching)
                  _SearchResults(query: _query)
                else ...[
                  SliverToBoxAdapter(child: _topics(context)),
                  if (_topic != null) _TopicPlaces(type: _topic!),
                  const SliverToBoxAdapter(child: SectionHeader('Hành trình nổi bật')),
                  const SliverToBoxAdapter(child: _FeaturedTrips()),
                  const SliverToBoxAdapter(child: SectionHeader('Tỉnh phổ biến & được ghé nhiều nhất')),
                  const _PopularGrid(),
                  const SliverToBoxAdapter(child: SectionHeader('Khám phá theo vùng')),
                  const _RegionCards(),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: Space.xxxl * 2)),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _searchField(BuildContext context) {
    final c = context.sc;
    OutlineInputBorder border(Color color, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.pill), borderSide: BorderSide(color: color, width: w));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.screen),
      child: TextField(
        controller: _search,
        onChanged: (v) {
          // Gõ liên tục chỉ gọi SEARCH 1 lần sau khi dừng 350 ms.
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 350), () => mounted ? setState(() => _query = v) : null);
        },
        textInputAction: TextInputAction.search,
        style: context.tt.bodyLarge,
        decoration: InputDecoration(
          hintText: 'Tìm tỉnh, địa danh…',
          hintStyle: context.tt.bodyLarge?.copyWith(color: c.textSecondary),
          prefixIcon: Icon(Icons.search, color: c.textSecondary),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Xoá tìm kiếm',
                  icon: Icon(Icons.close, color: c.textSecondary),
                  onPressed: () => setState(() {
                    _search.clear();
                    _query = '';
                  }),
                ),
          filled: true,
          fillColor: c.surfaceElevated,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: border(c.borderSubtle),
          enabledBorder: border(c.borderSubtle),
          focusedBorder: border(c.brandAccent, 1.5),
        ),
      ),
    );
  }

  Widget _topics(BuildContext context) {
    final types = ref.watch(placeTypesProvider);
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: SizedBox(
        height: 44,
        child: types.when(
          loading: () => const SkeletonChips(),
          error: (_, _) => const SizedBox.shrink(),
          data: (list) => ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: 4),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
            itemBuilder: (_, i) {
              final t = list[i];
              final sel = _topic == t.code;
              return Semantics(
                selected: sel,
                button: true,
                child: TopicChip(
                  label: t.name,
                  color: Color(t.color),
                  icon: placeTypeIcon(t.code),
                  selected: sel,
                  onTap: () => setState(() => _topic = sel ? null : t.code),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------- Tìm kiếm cục bộ ----------

const _src = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
final _dst = '${'a' * 17}${'e' * 11}${'i' * 5}${'o' * 17}${'u' * 11}${'y' * 5}d';

/// Bỏ dấu tiếng Việt để gõ "da lat" vẫn ra "Đà Lạt".
String _fold(String s) {
  final b = StringBuffer();
  for (final ch in s.toLowerCase().characters) {
    final i = _src.indexOf(ch);
    b.write(i >= 0 ? _dst[i] : ch);
  }
  return b.toString();
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final q = _fold(query.trim());
    final dests = ref.watch(destinationsProvider('VN')).value ?? const <Destination>[];
    final dHits = [for (final d in dests) if (_fold(d.name).contains(q) || _fold(d.landmarkVi).contains(q)) d];
    // API thật: SEARCH (địa điểm + người dùng) — tỉnh vẫn lọc tại máy từ danh mục đã cache.
    final api = ref.watch(useApiProvider) && query.trim().length >= 2;
    final remote = api ? ref.watch(searchProvider(query.trim())) : null;
    final places = api ? const <Place>[] : (ref.watch(placesProvider('lam-dong')).value ?? const <Place>[]);
    final pHits = [
      for (final p in places) if (_fold(p.name).contains(q) || _fold(p.typeName).contains(q)) p,
    ];
    final rPlaces = remote?.value?.places ?? const [];
    final rUsers = remote?.value?.users ?? const [];

    if (remote != null && remote.isLoading && dHits.isEmpty) {
      return const SliverToBoxAdapter(child: SkeletonList(count: 4));
    }
    if (dHits.isEmpty && pHits.isEmpty && rPlaces.isEmpty && rUsers.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyState(icon: Icons.search_off, title: 'Không tìm thấy kết quả', message: 'Thử tên tỉnh hoặc địa danh khác nhé.'),
      );
    }

    Widget tile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) => ListTile(
          minVerticalPadding: Space.md,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.screen),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.small)),
            child: Icon(icon, color: c.brandAccent, size: 22),
          ),
          title: Text(title, style: context.tt.titleMedium),
          subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
          trailing: Icon(Icons.chevron_right, color: c.textSecondary),
          onTap: onTap,
        );

    return SliverList.list(children: [
      if (dHits.isNotEmpty) ...[
        _groupLabel(context, 'Tỉnh / thành (${dHits.length})'),
        for (final d in dHits.take(20))
          tile(icon: Icons.map_outlined, title: d.name, subtitle: d.landmarkVi, onTap: () => context.push('/destination/${d.slug}')),
      ],
      if (pHits.isNotEmpty) ...[
        _groupLabel(context, 'Địa điểm (${pHits.length})'),
        for (final p in pHits)
          tile(icon: placeTypeIcon(p.type), title: p.name, subtitle: '${p.typeName} · ${p.provinceName}', onTap: () => context.push('/place/${p.id}')),
      ],
      if (rPlaces.isNotEmpty) ...[
        _groupLabel(context, 'Địa điểm (${rPlaces.length})'),
        for (final p in rPlaces)
          tile(icon: Icons.place_outlined, title: p.name, subtitle: [p.type, p.province].where((x) => x.isNotEmpty).join(' · '), onTap: () => context.push('/place/${p.id}')),
      ],
      if (rUsers.isNotEmpty) ...[
        _groupLabel(context, 'Lữ khách (${rUsers.length})'),
        for (final u in rUsers)
          tile(icon: Icons.person_outline, title: u.name.isEmpty ? '@${u.username}' : u.name, subtitle: u.username.isEmpty ? '' : '@${u.username}', onTap: () => context.push('/user/${u.id}')),
      ],
      if (remote != null && remote.isLoading) const SkeletonList(count: 2),
    ]);
  }

  Widget _groupLabel(BuildContext context, String t) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, Space.xs),
        child: Text(t.toUpperCase(), style: context.tt.labelMedium?.copyWith(color: context.sc.textSecondary, letterSpacing: .6)),
      );
}

// ---------- Địa điểm theo chủ đề đang chọn ----------

class _TopicPlaces extends ConsumerWidget {
  const _TopicPlaces({required this.type});
  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final places = (ref.watch(placesProvider('lam-dong')).value ?? const <Place>[]).where((p) => p.type == type).toList();
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, 0),
        child: places.isEmpty
            ? Text('Chưa có địa điểm nào thuộc chủ đề này trong cẩm nang.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary))
            : Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
                for (final p in places)
                  ActionChip(
                    avatar: Icon(p.visited ? Icons.check_circle : placeTypeIcon(p.type), size: 18, color: c.brandAccent),
                    label: Text(p.name),
                    backgroundColor: c.surface,
                    side: BorderSide(color: c.borderSubtle),
                    shape: const StadiumBorder(),
                    onPressed: () => context.push('/place/${p.id}'),
                  ),
              ]),
      ),
    );
  }
}

// ---------- Hành trình nổi bật ----------

class _FeaturedTrips extends ConsumerWidget {
  const _FeaturedTrips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Trạng thái thích lấy từ feedProvider (toggleLike) để đồng bộ với tab Hoạt động.
    final feed = {for (final f in ref.watch(feedProvider).value ?? const <FeedItem>[]) f.tripId: f};
    return AsyncView(
      skeleton: const SkeletonCarousel(),
      ref.watch(featuredTripsProvider),
      builder: (items) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.screen),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: Space.md),
            Builder(builder: (context) {
              final t = feed[items[i].tripId] ?? items[i];
              return TripCard(
                width: 280,
                title: t.title,
                coverSeed: t.coverSeed,
                coverUrl: t.coverUrl,
                authorAvatar: t.authorAvatar,
                days: t.days,
                distanceKm: t.distanceKm,
                route: t.route,
                photos: t.photos,
                place: t.place,
                author: t.author,
                authorSeed: t.authorSeed,
                likes: t.likes,
                liked: t.likedByMe,
                onLike: () => ref.read(feedProvider.notifier).toggleLike(t.tripId),
                onTap: () => context.push('/trip/${t.tripId}'),
              );
            }),
          ],
        ]),
      ),
    );
  }
}

// ---------- Tỉnh phổ biến ----------

class _PopularGrid extends ConsumerWidget {
  const _PopularGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamped = {for (final s in ref.watch(myStampsProvider).value ?? const <MyStamp>[]) s.slug};
    final popular = ref.watch(popularDestinationsProvider);
    return popular.when(
      loading: () => const SliverToBoxAdapter(
        child: SkeletonList(count: 4),
      ),
      error: (e, _) => SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(Space.xxl), child: Text('Không tải được dữ liệu: $e'))),
      data: (list) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: Space.screen),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: Space.md, crossAxisSpacing: Space.md, childAspectRatio: .78),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final d = list[i];
            return _PopularTile(slug: d.slug, name: d.name, seed: d.seed, visitors: d.visitors, visited: d.visited || stamped.contains(d.slug));
          },
        ),
      ),
    );
  }
}

class _PopularTile extends StatelessWidget {
  const _PopularTile({required this.slug, required this.name, required this.seed, required this.visitors, required this.visited});
  final String slug, name;
  final int seed, visitors;
  final bool visited;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      button: true,
      label: '$name, ${visited ? 'đã đến' : 'chưa đến'}, ${fmtInt(visitors)} lượt ghé',
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: c.borderSubtle)),
        child: InkWell(
          onTap: () => context.push('/destination/$slug'),
          child: Stack(fit: StackFit.expand, children: [
            PhotoBox(seed: seed, radius: 0, grayscale: !visited),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xA6000000)]),
              ),
            ),
            Positioned(left: 10, top: 10, child: _StatusPill(visited: visited)),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.people_outline, size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('${fmtInt(visitors)} lượt ghé',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tt.labelMedium?.copyWith(color: Colors.white70, fontFeatures: const [FontFeature.tabularFigures()])),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.visited});
  final bool visited;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final bg = visited ? c.brandAccent : Colors.black.withValues(alpha: .5);
    final fg = visited ? (context.isDark ? StampaColors.nightAtlas : Colors.white) : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(visited ? Icons.check_circle : Icons.radio_button_unchecked, size: 14, color: fg),
        const SizedBox(width: 4),
        Text(visited ? 'Đã đến' : 'Chưa đến', style: context.tt.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ---------- Khám phá theo vùng ----------

class _RegionCards extends ConsumerWidget {
  const _RegionCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stamped = {for (final s in ref.watch(myStampsProvider).value ?? const <MyStamp>[]) s.slug};
    return SliverToBoxAdapter(
      child: AsyncView(
        skeleton: const SkeletonList(count: 3),
        ref.watch(vnRegionsProvider),
        builder: (list) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.screen),
          child: Column(children: [
            for (final r in list) ...[
              _RegionCard(region: r, visited: r.provinces.where((p) => stamped.contains(p.slug)).length),
              const SizedBox(height: Space.md),
            ],
          ]),
        ),
      ),
    );
  }
}

class _RegionCard extends ConsumerWidget {
  const _RegionCard({required this.region, required this.visited});
  final VnRegion region;
  final int visited;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = RegionColors.forVnRegion(region.code);
    final total = region.provinces.length;
    const ink = StampaColors.nightAtlas; // chữ tối trên nền pastel — đủ tương phản ở cả 2 mode
    return Semantics(
      button: true,
      label: '${region.name}: đã đến $visited trên $total tỉnh',
      excludeSemantics: true,
      child: Material(
        color: color.withValues(alpha: context.isDark ? .85 : .7),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile)),
        child: InkWell(
          onTap: () => _openRegion(context, ref),
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(region.name, style: context.tt.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w700)),
                  const SizedBox(height: Space.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : visited / total,
                      minHeight: 6,
                      backgroundColor: ink.withValues(alpha: .15),
                      color: ink.withValues(alpha: .75),
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: Space.lg),
              Text('$visited/$total',
                  style: context.tt.headlineMedium?.copyWith(color: ink, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
              const SizedBox(width: 4),
              Text('tỉnh', style: context.tt.labelMedium?.copyWith(color: ink)),
              const Icon(Icons.chevron_right, color: ink),
            ]),
          ),
        ),
      ),
    );
  }

  void _openRegion(BuildContext context, WidgetRef ref) {
    final names = {for (final d in ref.read(destinationsProvider('VN')).value ?? const <Destination>[]) d.slug: d.name};
    final stamped = {for (final s in ref.read(myStampsProvider).value ?? const <MyStamp>[]) s.slug};
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: context.sc.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
      builder: (sheet) {
        final c = sheet.sc;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: .5,
          maxChildSize: .9,
          minChildSize: .3,
          builder: (_, scroll) => ListView(controller: scroll, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.sm),
              child: Text(region.name, style: sheet.tt.headlineMedium),
            ),
            for (final p in region.provinces)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: Space.screen),
                leading: Icon(stamped.contains(p.slug) ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: stamped.contains(p.slug) ? c.brandAccent : c.textSecondary),
                title: Text(names[p.slug] ?? p.slug),
                subtitle: Text(stamped.contains(p.slug) ? 'Đã đóng dấu' : 'Chưa đến', style: sheet.tt.labelMedium?.copyWith(color: c.textSecondary)),
                trailing: Icon(Icons.chevron_right, color: c.textSecondary),
                onTap: () {
                  Navigator.of(sheet).pop();
                  context.push('/destination/${p.slug}');
                },
              ),
            const SizedBox(height: Space.xxl),
          ]),
        );
      },
    );
  }
}
