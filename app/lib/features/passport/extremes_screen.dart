import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';

/// SCR-05 — Điểm cực, Huy hiệu & Nơi đã đến.
class ExtremesScreen extends ConsumerWidget {
  const ExtremesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final points = ref.watch(extremePointsProvider('VN'));
    final badges = ref.watch(badgesProvider);
    final visited = ref.watch(visitedPlacesProvider);
    final types = ref.watch(placeTypesProvider).value ?? const <PlaceType>[];
    final typeColor = {for (final t in types) t.code: Color(t.color)};

    return Scaffold(
      backgroundColor: c.canvas,
      appBar: AppBar(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        title: Text('Điểm cực & Nơi đã đến', style: context.tt.titleMedium),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: Space.xxxl), children: [
        // 1. Điểm cực
        AsyncView(points, skeleton: const SkeletonList(count: 4, padding: EdgeInsets.zero), builder: (list) {
          final touched = list.where((p) => p.touched).length;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.md),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Text('${list.length} Điểm cực Việt Nam', style: context.tt.headlineMedium)),
                Text('$touched/${list.length} đã chạm',
                    style: context.tt.labelMedium?.copyWith(color: c.brandAccent, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.md,
                crossAxisSpacing: Space.md,
                childAspectRatio: .78,
                children: [for (final p in list) _ExtremeCard(p)],
              ),
            ),
          ]);
        }),
        // 2. Huy hiệu (GĐ2)
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.xxl, Space.screen, Space.md),
          child: Row(children: [
            Expanded(child: Text('Huy hiệu', style: context.tt.headlineMedium)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
              child: Text('Sắp ra mắt · GĐ2', style: context.tt.labelSmall?.copyWith(color: c.textSecondary)),
            ),
          ]),
        ),
        AsyncView(badges, skeleton: const SkeletonList(count: 2, padding: EdgeInsets.zero), builder: (list) => Column(children: [for (final b in list) _BadgeRow(b)])),
        // 3. Nơi đã đến
        const SectionHeader('Nơi đã đến'),
        AsyncView(visited, skeleton: const SkeletonList(count: 3, padding: EdgeInsets.zero), builder: (groups) {
          if (groups.isEmpty) {
            return const EmptyState(title: 'Chưa có nơi nào', message: 'Bật ghi hành trình để Stampa tự lưu những nơi bạn ghé.', icon: Icons.place_outlined);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final g in groups) _VisitedGroupView(group: g, color: typeColor[g.type] ?? c.textSecondary),
          ]);
        }),
      ]),
    );
  }
}

class _ExtremeCard extends StatelessWidget {
  const _ExtremeCard(this.p);
  final ExtremePoint p;

  static const _dir = {'north': 'Cực Bắc', 'south': 'Cực Nam', 'east': 'Cực Đông', 'west': 'Cực Tây'};

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: '${_dir[p.code] ?? ''} ${p.name}, ${p.province}, ${p.touched ? 'đã chạm ngày ${dmy(p.touchedAt!)}' : 'chưa đến'}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: p.touched ? c.brandAccent.withValues(alpha: .6) : c.borderSubtle, width: p.touched ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              PhotoBox(seed: p.code.hashCode, grayscale: !p.touched, radius: 0),
              if (!p.touched) ColoredBox(color: c.canvas.withValues(alpha: .25)),
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Text(_dir[p.code] ?? p.code, style: context.tt.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(height: 1.3)),
              Text(p.province, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
              const SizedBox(height: 6),
              Row(children: [
                Icon(p.touched ? Icons.check_circle : Icons.lock_outline, size: 16, color: p.touched ? c.brandAccent : c.textSecondary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    p.touched ? 'Đã chạm · ${dmy(p.touchedAt!)}' : 'Chưa đến',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tt.labelSmall?.copyWith(
                        color: p.touched ? c.brandAccent : c.textSecondary, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow(this.b);
  final Badge b;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final v = b.target == 0 ? 0.0 : (b.progress / b.target).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.md),
      child: Semantics(
        label: 'Huy hiệu ${b.name}: ${b.progress} trên ${b.target}',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(Space.lg),
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.surfaceElevated),
              child: Icon(Icons.military_tech_outlined, color: c.textSecondary),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(b.name, style: context.tt.titleMedium)),
                  Text('${fmtInt(b.progress)}/${fmtInt(b.target)}',
                      style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
                const SizedBox(height: Space.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.pill),
                  child: LinearProgressIndicator(value: v, minHeight: 6, backgroundColor: c.surfaceElevated, color: c.brandAccent),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _VisitedGroupView extends StatelessWidget {
  const _VisitedGroupView({required this.group, required this.color});
  final VisitedGroup group;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Row(children: [
            Icon(placeTypeIcon(group.type), size: 18, color: color),
            const SizedBox(width: 6),
            Text('${group.typeName} · ${group.items.length}', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600)),
          ]),
        ),
        Container(
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < group.items.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 64, color: c.borderSubtle),
              _VisitedTile(item: group.items[i], type: group.type, typeName: group.typeName, color: color),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _VisitedTile extends StatelessWidget {
  const _VisitedTile({required this.item, required this.type, required this.typeName, required this.color});
  final ({String id, String name, String province, int visits}) item;
  final String type, typeName;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      button: true,
      label: '$typeName ${item.name}, ${item.province}, ghé ${item.visits} lần',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push('/place/${item.id}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: color.withValues(alpha: .18), borderRadius: BorderRadius.circular(Radii.small)),
                child: Icon(placeTypeIcon(type), size: 20, color: color),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  Text(item.province, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill)),
                child: Text('×${item.visits}',
                    style: context.tt.labelMedium?.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: c.textSecondary),
            ]),
          ),
        ),
      ),
    );
  }
}
