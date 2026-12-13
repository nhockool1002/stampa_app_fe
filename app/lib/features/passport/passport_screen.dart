import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/vn_dot_map.dart';
import '../share/share_sheet.dart';

/// SCR-03 — Hộ chiếu: Tổng quan & Bản đồ phủ màu (Tab gốc).
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final world = ref.watch(worldScopeProvider);
    final summary = ref.watch(passportSummaryProvider(world));
    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(passportSummaryProvider(world)),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.xxxl),
            children: [
              const _TopBar(),
              const SizedBox(height: Space.lg),
              world ? const _WorldHero() : const _VnHero(),
              const SizedBox(height: Space.lg),
              AsyncView(summary, builder: (s) => _StatsGrid(s)),
              const SizedBox(height: Space.lg),
              AsyncView(summary, builder: (s) => _QuickCards(s)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final world = ref.watch(worldScopeProvider);
    final me = ref.watch(meProvider).value;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Semantics(header: true, child: Text('Hộ chiếu', style: context.tt.headlineLarge))),
        IconButton(
          tooltip: 'Chia sẻ',
          icon: Icon(Icons.ios_share, color: c.textPrimary),
          onPressed: () => showShareSheet(context),
        ),
        IconButton(
          tooltip: 'Cài đặt',
          icon: Icon(Icons.settings_outlined, color: c.textPrimary),
          onPressed: () => context.push('/settings'),
        ),
        const SizedBox(width: Space.xs),
        Semantics(
          button: true,
          label: 'Hồ sơ của tôi',
          child: InkResponse(
            radius: 26,
            onTap: () => context.push('/profile'),
            child: SizedBox.square(
              dimension: 44,
              child: Center(child: Avatar(seed: me?.avatarSeed ?? 0, name: me?.displayName ?? '', size: 36)),
            ),
          ),
        ),
      ]),
      const SizedBox(height: Space.md),
      PillSegment<bool>(
        values: const [false, true],
        labels: const ['Việt Nam', 'Thế giới'],
        selected: world,
        onChanged: (v) => ref.read(worldScopeProvider.notifier).set(v),
      ),
    ]);
  }
}

/// Thẻ bản đồ lớn — bo 24. Light: nền giấy + viền nét đứt như bìa trong hộ chiếu.
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.headline, required this.child, required this.semantics});
  final Widget headline, child;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final body = Container(
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.borderSubtle)),
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(label: semantics, excludeSemantics: true, child: headline),
        const SizedBox(height: Space.md),
        child,
      ]),
    );
    if (context.isDark) return body;
    return CustomPaint(foregroundPainter: _DashedBorderPainter(color: StampaColors.forestStamp.withValues(alpha: .35)), child: body);
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 7.0, dash = 6.0, gap = 4.0;
    final rect = RRect.fromRectAndRadius((Offset.zero & size).deflate(inset), const Radius.circular(Radii.card - inset));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final m in (Path()..addRRect(rect)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter o) => o.color != color;
}

/// "10 tỉnh • 16% Việt Nam" — Display 40/48 tabular.
class _Headline extends StatelessWidget {
  const _Headline({required this.count, required this.unit, required this.percent, required this.scope});
  final int count, percent;
  final String unit, scope;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final big = context.tt.displayLarge?.copyWith(color: c.brandAccent);
    final small = context.tt.titleMedium?.copyWith(color: c.textPrimary);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(TextSpan(children: [
        TextSpan(text: fmtInt(count), style: big),
        TextSpan(text: ' $unit', style: small),
        TextSpan(text: '  •  ', style: small?.copyWith(color: c.textSecondary)),
        TextSpan(text: '$percent%', style: big),
        TextSpan(text: ' $scope', style: small),
      ])),
    );
  }
}

class _VnHero extends ConsumerWidget {
  const _VnHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final stamps = ref.watch(myStampsProvider);
    final regions = ref.watch(vnRegionsProvider);
    final dests = ref.watch(destinationsProvider('VN'));
    if (stamps.isLoading || regions.isLoading || dests.isLoading) {
      return const SizedBox(height: 340, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    }
    final stamped = {for (final s in stamps.value ?? const <MyStamp>[]) s.slug};
    final total = (dests.value ?? const []).length;
    final pct = total == 0 ? 0 : (stamped.length * 100 / total).round();
    final regs = regions.value ?? const <VnRegion>[];
    return _HeroCard(
      semantics: 'Đã đóng dấu ${stamped.length} trên $total tỉnh, $pct phần trăm Việt Nam',
      headline: _Headline(count: stamped.length, unit: 'tỉnh', percent: pct, scope: 'Việt Nam'),
      child: Column(children: [
        VnDotMap(regions: regs, stamped: stamped, height: 280),
        const SizedBox(height: Space.md),
        Wrap(spacing: Space.md, runSpacing: 6, children: [
          for (final r in regs)
            _LegendDot(
              color: RegionColors.forVnRegion(r.code),
              label: '${r.name} ${r.provinces.where((p) => stamped.contains(p.slug)).length}/${r.provinces.length}',
            ),
          _LegendDot(color: c.unvisited, label: 'Chưa đến'),
        ]),
      ]),
    );
  }
}

/// Châu lục → các mã khu vực trong bộ dấu.
const _continents = [
  (name: 'Châu Á', codes: {'SEA', 'EA', 'SA', 'WA', 'CA', 'NA'}),
  (name: 'Châu Âu', codes: {'EU'}),
  (name: 'Châu Phi', codes: {'AFN', 'AFW', 'AFC', 'AFE', 'AFS'}),
  (name: 'Châu Mỹ', codes: {'AMN', 'AMC', 'AMS'}),
  (name: 'Châu Đại Dương & Vùng cực', codes: {'OC', 'PO'}),
];

/// Màu cấp Thế giới — §2.2.
Color _worldColor(String region) => switch (region) {
      'EU' => RegionColors.blue,
      'SEA' => RegionColors.green,
      'AFN' || 'AFW' || 'AFC' || 'AFE' || 'AFS' => RegionColors.earthYellow,
      'WA' || 'AMS' => RegionColors.earthOrange,
      'EA' => RegionColors.roseBrown,
      'AMN' || 'AMC' => RegionColors.purple,
      'SA' => RegionColors.coral,
      _ => RegionColors.teal,
    };

class _WorldHero extends ConsumerWidget {
  const _WorldHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final countries = ref.watch(countriesProvider);
    final mine = ref.watch(myCountryStampsProvider);
    if (countries.isLoading || mine.isLoading) {
      return const SizedBox(height: 340, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    }
    final all = countries.value ?? const <CountryInfo>[];
    final stamped = (mine.value ?? const <String, DateTime>{}).keys.toSet();
    final pct = all.isEmpty ? 0 : (stamped.length * 100 / all.length).round();
    return _HeroCard(
      semantics: 'Đã đóng dấu ${stamped.length} trên ${all.length} quốc gia, $pct phần trăm Thế giới',
      headline: _Headline(count: stamped.length, unit: 'quốc gia', percent: pct, scope: 'Thế giới'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final ct in _continents) _ContinentRow(name: ct.name, list: all.where((e) => ct.codes.contains(e.region)).toList(), stamped: stamped),
        Text('Mỗi chấm là một quốc gia / vùng lãnh thổ · chấm có viền = đã đóng dấu',
            style: context.tt.labelSmall?.copyWith(color: c.textSecondary)),
      ]),
    );
  }
}

class _ContinentRow extends StatelessWidget {
  const _ContinentRow({required this.name, required this.list, required this.stamped});
  final String name;
  final List<CountryInfo> list;
  final Set<String> stamped;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final n = list.where((e) => stamped.contains(e.iso)).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: context.tt.labelMedium?.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600))),
          Text('$n/${list.length}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 3, runSpacing: 3, children: [
          for (final k in list)
            Tooltip(
              message: k.name,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stamped.contains(k.iso) ? _worldColor(k.region) : c.unvisited,
                  border: stamped.contains(k.iso) ? Border.all(color: c.textPrimary, width: 1) : null,
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: context.tt.labelSmall?.copyWith(color: context.sc.textSecondary)),
      ]);
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid(this.s);
  final PassportSummary s;

  @override
  Widget build(BuildContext context) {
    Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: a), const SizedBox(width: Space.md), Expanded(child: b)]),
        );
    return Column(children: [
      row(
        StatTile(value: '${fmtInt(s.distanceKm)} km', label: 'Quãng đường', icon: Icons.route_outlined, highlight: true),
        StatTile(value: fmtDuration(s.movingSeconds), label: 'Thời gian di chuyển', icon: Icons.schedule_outlined),
      ),
      const SizedBox(height: Space.md),
      row(
        StatTile(value: '${fmtInt(s.tripsCount)} chuyến', label: 'Hành trình', icon: Icons.luggage_outlined),
        StatTile(value: '${fmtInt(s.landmarks)} / ${fmtInt(s.likes)} thích', label: 'Dấu mốc', icon: Icons.favorite_border),
      ),
    ]);
  }
}

class _QuickCards extends ConsumerWidget {
  const _QuickCards(this.s);
  final PassportSummary s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(destinationsProvider('VN')).value?.length ?? 0;
    final stamped = ref.watch(myStampsProvider).value?.length ?? 0;
    return Column(children: [
      _QuickCard(
        icon: Icons.approval_outlined,
        title: 'Bộ sưu tập $total tỉnh',
        value: '$stamped/$total',
        caption: 'đã đóng dấu',
        progress: total == 0 ? 0 : stamped / total,
        onTap: () => context.push('/passport/stamps'),
      ),
      const SizedBox(height: Space.md),
      _QuickCard(
        icon: Icons.explore_outlined,
        title: '${s.extremeTotal} Điểm cực Việt Nam',
        value: '${s.extremeTouched}/${s.extremeTotal}',
        caption: 'đã chạm',
        progress: s.extremeTotal == 0 ? 0 : s.extremeTouched / s.extremeTotal,
        onTap: () => context.push('/passport/extremes'),
      ),
    ]);
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.value, required this.caption, required this.progress, required this.onTap});
  final IconData icon;
  final String title, value, caption;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      button: true,
      label: '$title, $value $caption',
      excludeSemantics: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile), side: BorderSide(color: c.borderSubtle)),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.tile),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.small)),
                child: Icon(icon, color: c.brandAccent),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: context.tt.titleMedium),
                  const SizedBox(height: Space.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: c.surfaceElevated, color: c.brandAccent),
                  ),
                ]),
              ),
              const SizedBox(width: Space.md),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(value, style: context.tt.headlineMedium?.copyWith(color: c.textPrimary, fontFeatures: const [FontFeature.tabularFigures()])),
                Text(caption, style: context.tt.labelSmall?.copyWith(color: c.textSecondary)),
              ]),
              Icon(Icons.chevron_right, color: c.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}
