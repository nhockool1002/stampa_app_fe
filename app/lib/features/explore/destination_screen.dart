import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/api/api_client.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stampa_map.dart';
import '../../widgets/stamp_view.dart';
import '../passport/past_visit.dart';

/// SCR-12 — Trang Tỉnh / Điểm đến.
class DestinationScreen extends ConsumerWidget {
  const DestinationScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final page = ref.watch(destinationPageProvider(slug));
    return Scaffold(
      backgroundColor: c.canvas,
      body: page.when(
        loading: () => const SkeletonDetail(),
        // Khách / mất mạng / server chưa có trang này: vẫn đóng dấu được trên máy.
        error: (e, _) => SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const BackButton(),
            if (e is ApiException && (e.isAuth || e.isNetwork))
              ErrorState(error: e, onRetry: () => ref.invalidate(destinationPageProvider(slug)))
            else
              const EmptyState(icon: Icons.map_outlined, title: 'Chưa có thông tin nơi này', message: 'Stampa đang biên soạn nội dung cho điểm đến này.'),
            Center(child: PastVisitButton(slug: slug)),
          ]),
        ),
        data: (d) => _Body(page: d),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.page});
  final DestinationPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasContent = page.placeIds.isNotEmpty;
    return CustomScrollView(slivers: [
      _Hero(page: page),
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, 0), child: PastVisitButton(slug: page.slug))),
      if (!hasContent)
        SliverToBoxAdapter(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.card),
                child: SizedBox(
                  height: 200,
                  child: Semantics(
                    label: 'Bản đồ ${page.name}',
                    child: StampaMap(interactive: false, focus: ref.watch(provinceFocusProvider(page.slug)).value, routes: const []),
                  ),
                ),
              ),
            ),
            const EmptyState(
              title: 'Cẩm nang đang được biên soạn',
              message: 'Stampa đang tuyển chọn địa điểm & lịch trình cho nơi này. Bạn vẫn có thể đóng dấu khi đến bằng GPS.',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: OutlinedButton.icon(
                onPressed: () => context.go('/explore'),
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Xem điểm đến khác'),
              ),
            ),
          ]),
        )
      else ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, 0),
          sliver: SliverList.list(children: [
            _SeasonCard(text: page.seasonText),
            const SizedBox(height: Space.md),
            Row(children: [
              Expanded(child: StatTile(value: fmtInt(page.placesCount), label: 'địa điểm', icon: Icons.place_outlined)),
              const SizedBox(width: Space.sm),
              Expanded(child: StatTile(value: fmtInt(page.myVisits), label: 'lượt đã tới', icon: Icons.check_circle_outline, highlight: true)),
              const SizedBox(width: Space.sm),
              Expanded(child: StatTile(value: fmtInt(page.typesCount), label: 'loại', icon: Icons.category_outlined)),
            ]),
            const SizedBox(height: Space.lg),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: () => context.push('/destination/${page.slug}/guide'),
                icon: const Icon(Icons.menu_book_outlined, size: 20),
                label: const Text('Thông tin & Lịch trình gợi ý'),
              ),
            ),
          ]),
        ),
        _PlacesSection(slug: page.slug),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: Space.xxxl * 2)),
    ]);
  }
}

// ---------- Hero ----------

class _Hero extends ConsumerWidget {
  const _Hero({required this.page});
  final DestinationPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final mine = (ref.watch(myStampsProvider).value ?? const <MyStamp>[]).where((s) => s.slug == page.slug).firstOrNull;
    final dest = (ref.watch(destinationsProvider('VN')).value ?? const <Destination>[]).where((d) => d.slug == page.slug).firstOrNull;
    final stamped = page.stamped || mine != null;
    final frame = mine?.frame ?? dest?.recommendedFrame ?? 'C';
    final hasStampAsset = dest != null;
    return SliverAppBar(
      pinned: true,
      expandedHeight: 340,
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      leading: const _CircleBack(),
      flexibleSpace: LayoutBuilder(builder: (context, box) {
        final top = MediaQuery.paddingOf(context).top;
        final collapsed = box.maxHeight <= kToolbarHeight + top + 8;
        return Stack(fit: StackFit.expand, children: [
          AnimatedOpacity(
            opacity: collapsed ? 0 : 1,
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 150),
            child: Stack(fit: StackFit.expand, children: [
              PhotoBox(seed: page.heroSeed, url: page.heroUrl, radius: 0, grayscale: !stamped),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, .35, 1], colors: [Color(0x66000000), Colors.transparent, Color(0xCC000000)]),
                ),
              ),
              Positioned(
                left: Space.screen,
                right: Space.screen,
                bottom: Space.xl,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(page.regionName.toUpperCase(), style: context.tt.labelMedium?.copyWith(color: Colors.white70, letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text(page.name, style: context.tt.headlineLarge?.copyWith(color: Colors.white)),
                      const SizedBox(height: Space.sm),
                      _StatusBadge(stamped: stamped, date: mine?.stampedAt ?? page.stampedAt),
                    ]),
                  ),
                  if (hasStampAsset)
                    Semantics(
                      label: stamped ? 'Con dấu ${page.name}' : 'Con dấu ${page.name} chưa mở khoá',
                      child: Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: stamped ? StampaColors.paper : Colors.black.withValues(alpha: .35),
                          borderRadius: BorderRadius.circular(Radii.tile),
                        ),
                        child: StampView(onPaper: true, 
                          country: 'VN',
                          slug: page.slug,
                          frame: frame,
                          look: stamped ? StampLook.stamped : StampLook.unvisited,
                          date: mine?.stampedAt ?? page.stampedAt,
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
          if (collapsed)
            Positioned(
              top: top,
              left: 64,
              right: Space.screen,
              height: kToolbarHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(page.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium),
              ),
            ),
        ]);
      }),
    );
  }
}

class _CircleBack extends StatelessWidget {
  const _CircleBack();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: Colors.black.withValues(alpha: .35),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Quay lại',
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.canPop() ? context.pop() : context.go('/explore'),
          ),
        ),
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.stamped, this.date});
  final bool stamped;
  final DateTime? date;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final bg = stamped ? c.brandAccent : Colors.black.withValues(alpha: .45);
    final fg = stamped ? (context.isDark ? StampaColors.nightAtlas : Colors.white) : Colors.white;
    final text = stamped ? (date == null ? 'Đã đóng dấu' : 'Đã đóng dấu · ${dmy(date!)}') : 'Chưa đến';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.pill), border: stamped ? null : Border.all(color: Colors.white38)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(stamped ? Icons.verified_outlined : Icons.radio_button_unchecked, size: 16, color: fg),
        const SizedBox(width: 6),
        Text(text, style: context.tt.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.small)),
          child: Icon(Icons.wb_sunny_outlined, color: c.brandAccent),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Mùa đẹp', style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            const SizedBox(height: 2),
            Text(text, style: context.tt.bodyLarge),
          ]),
        ),
      ]),
    );
  }
}

// ---------- Bản đồ cụm + danh sách địa điểm ----------

class _PlacesSection extends ConsumerWidget {
  const _PlacesSection({required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider(slug));
    final types = {for (final t in ref.watch(placeTypesProvider).value ?? const <PlaceType>[]) t.code: Color(t.color)};
    final wish = ref.watch(wishlistProvider);
    return SliverToBoxAdapter(
      child: AsyncView(
        skeleton: const SkeletonList(count: 4),
        places,
        builder: (list) {
          final groups = <String, List<Place>>{};
          for (final p in list) {
            (groups[p.typeName] ??= []).add(p);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SectionHeader('Bản đồ điểm nổi bật'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.card),
                child: SizedBox(
                  height: 200,
                  child: Semantics(
                    label: 'Bản đồ ${list.length} địa điểm nổi bật',
                    child: StampaMap(
                      interactive: false,
                      focus: ref.watch(provinceFocusProvider(slug)).value,
                      routes: const [],
                      padding: 40,
                      clusters: [for (final p in list) (pos: LatLng(p.lat, p.lng), count: 1, seed: p.seed)],
                      onClusterTap: (i) => context.push('/place/${list[i].id}'),
                    ),
                  ),
                ),
              ),
            ),
            for (final g in groups.entries) ...[
              SectionHeader(g.key),
              for (final p in g.value)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.md),
                  child: _PlaceCard(
                    place: p,
                    typeColor: types[p.type] ?? context.sc.brandAccent,
                    wished: wish.contains(p.id),
                    onWish: () => ref.read(wishlistProvider.notifier).toggle(p.id),
                    onTap: () => context.push('/place/${p.id}'),
                  ),
                ),
            ],
          ]);
        },
      ),
    );
  }
}

/// Place Card §4.6
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.typeColor, required this.wished, required this.onWish, required this.onTap});
  final Place place;
  final Color typeColor;
  final bool wished;
  final VoidCallback onWish, onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final p = place;
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile), side: BorderSide(color: c.borderSubtle)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Row(children: [
            Stack(clipBehavior: Clip.none, children: [
              PhotoBox(seed: p.seed, width: 72, height: 72, radius: Radii.small, grayscale: !p.visited),
              if (p.visited)
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Semantics(
                    label: 'Đã ghé',
                    child: Container(
                      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
                      child: Icon(Icons.check_circle, size: 22, color: c.brandAccent),
                    ),
                  ),
                ),
            ]),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(placeTypeIcon(p.type), size: 14, color: typeColor),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('${p.typeName} · ${p.provinceName}${p.visited ? ' · Đã ghé' : ''}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text(p.summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
              ]),
            ),
            IconButton(
              tooltip: wished ? 'Bỏ khỏi Muốn đến' : 'Lưu Muốn đến',
              isSelected: wished,
              onPressed: onWish,
              icon: Icon(Icons.bookmark_border, color: c.textSecondary),
              selectedIcon: Icon(Icons.bookmark, color: c.brandAccent),
            ),
          ]),
        ),
      ),
    );
  }
}
