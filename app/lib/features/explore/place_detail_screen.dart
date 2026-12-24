import 'package:flutter/services.dart';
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

/// SCR-14 — Chi tiết Địa điểm.
class PlaceDetailScreen extends ConsumerStatefulWidget {
  const PlaceDetailScreen({super.key, required this.placeId});
  final String placeId;

  @override
  ConsumerState<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends ConsumerState<PlaceDetailScreen> {
  final _pager = PageController();
  int _page = 0;

  /// Lượt check-in thêm trong phiên (mock MARK_VISITED).
  int _extraVisits = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final place = ref.watch(placeProvider(widget.placeId));
    return Scaffold(
      backgroundColor: c.canvas,
      body: place.when(
        loading: () => const SkeletonDetail(heroHeight: 240, rows: 2),
        error: (e, _) => e is ApiException && (e.isAuth || e.isNetwork)
            ? SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const BackButton(),
            ErrorState(error: e, onRetry: () => ref.invalidate(placeProvider(widget.placeId))),
          ]),
        )
            : const SafeArea(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  BackButton(),
                  EmptyState(icon: Icons.place_outlined, title: 'Không tìm thấy địa điểm'),
                ]),
              ),
        data: (p) => _content(context, p),
      ),
    );
  }

  Widget _content(BuildContext context, Place p) {
    final c = context.sc;
    final wished = ref.watch(wishlistProvider).contains(p.id);
    final visits = p.visits + _extraVisits;
    final visited = p.visited || _extraVisits > 0;
    final typeColor = (ref.watch(placeTypesProvider).value ?? const <PlaceType>[]).where((t) => t.code == p.type).map((t) => Color(t.color)).firstOrNull ?? c.brandAccent;
    // Ảnh cộng đồng từ server; bản demo vẽ 4 ảnh giữ chỗ.
    final urls = p.photoUrls;
    final seeds = [for (var i = 0; i < (urls.isNotEmpty ? urls.length : ref.watch(useApiProvider) ? 1 : 4); i++) p.seed + i * 7];

    return CustomScrollView(slivers: [
      SliverAppBar(
        pinned: true,
        expandedHeight: 320,
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        leading: Padding(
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
        ),
        flexibleSpace: FlexibleSpaceBar(
          background: Stack(fit: StackFit.expand, children: [
            Semantics(
              label: 'Ảnh cộng đồng ${_page + 1} trên ${seeds.length}',
              child: PageView.builder(
                controller: _pager,
                itemCount: seeds.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => PhotoBox(seed: seeds[i], url: urls.elementAtOrNull(i), radius: 0),
              ),
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [0, .3, .75, 1], colors: [Color(0x66000000), Colors.transparent, Colors.transparent, Color(0x99000000)]),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: Space.md,
              child: IgnorePointer(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < seeds.length; i++)
                    AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: i == _page ? 1 : .5), borderRadius: BorderRadius.circular(Radii.pill)),
                    ),
                ]),
              ),
            ),
            Positioned(
              right: Space.md,
              bottom: Space.md,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.photo_camera_outlined, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text('Ảnh cộng đồng', style: context.tt.labelSmall?.copyWith(color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, Space.xxxl * 2),
        sliver: SliverList.list(children: [
          Wrap(spacing: Space.sm, runSpacing: Space.sm, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _Badge(icon: placeTypeIcon(p.type), label: p.typeName, iconColor: typeColor),
            _Badge(icon: Icons.map_outlined, label: p.provinceName, iconColor: c.textSecondary),
            if (visited) _Badge(icon: Icons.check_circle, label: 'Đã ghé ×$visits', iconColor: c.brandAccent),
          ]),
          const SizedBox(height: Space.md),
          Text(p.name, style: context.tt.headlineLarge),
          const SizedBox(height: Space.sm),
          Text(p.summary, style: context.tt.bodyLarge?.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.xl),
          Container(
            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.tile), border: Border.all(color: c.borderSubtle)),
            child: Column(children: [
              _InfoRow(icon: Icons.terrain_outlined, label: 'Độ cao', value: '${fmtInt(p.elevationM)} m'),
              Divider(height: 1, color: c.borderSubtle),
              _InfoRow(
                icon: Icons.my_location_outlined,
                label: 'Toạ độ GPS',
                value: '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}',
                trailing: IconButton(
                  tooltip: 'Sao chép toạ độ',
                  icon: Icon(Icons.copy_rounded, size: 20, color: c.textSecondary),
                  onPressed: () => _copyCoords(p),
                ),
              ),
              Divider(height: 1, color: c.borderSubtle),
              _InfoRow(icon: Icons.people_outline, label: 'Cộng đồng', value: '${fmtInt(p.visitorsCount)} người đã ghé'),
            ]),
          ),
          const SizedBox(height: Space.xl),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: () => _openDirections(p),
              icon: const Icon(Icons.directions_outlined, size: 20),
              label: const Text('Mở chỉ đường'),
            ),
          ),
          const SizedBox(height: Space.md),
          Row(children: [
            Expanded(
              child: _GhostButton(
                icon: wished ? Icons.bookmark : Icons.bookmark_border,
                iconColor: wished ? c.brandAccent : c.textPrimary,
                label: wished ? 'Đã lưu Muốn đến' : 'Lưu "Muốn đến"',
                onPressed: () {
                  ref.read(wishlistProvider.notifier).toggle(p.id);
                  _snack(wished ? 'Đã bỏ ${p.name} khỏi Muốn đến' : 'Đã lưu ${p.name} vào Muốn đến');
                },
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: _GhostButton(
                icon: visited ? Icons.check_circle : Icons.check_circle_outline,
                iconColor: visited ? c.brandAccent : c.textPrimary,
                label: visited ? 'Đã ghé ×$visits' : 'Đánh dấu đã ghé',
                onPressed: () {
                  setState(() => _extraVisits++);
                  HapticFeedback.lightImpact();
                  // CREATE_CHECKIN — xếp hàng, gửi khi có mạng.
                  final store = ref.read(offlineStoreProvider);
                  store.enqueue('CREATE_CHECKIN', {
                    'client_checkin_id': newClientId(), 'place_id': p.id, 'lat': p.lat, 'lng': p.lng, 'accuracy_m': 30,
                    'at': DateTime.now().toUtc().toIso8601String(),
                  }).then((_) => ref.invalidate(syncProvider));
                  _snack('Đã ghi nhận check-in tại ${p.name} (lần ${p.visits + _extraVisits})');
                },
              ),
            ),
          ]),
        ]),
      ),
    ]);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  void _copyCoords(Place p) {
    Clipboard.setData(ClipboardData(text: '${p.lat}, ${p.lng}'));
    _snack('Đã sao chép toạ độ');
  }

  void _openDirections(Place p) {
    final c = context.sc;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.sm),
            child: Text('Chỉ đường đến ${p.name}', style: sheet.tt.headlineMedium),
          ),
          for (final app in const [('Google Maps', Icons.map_outlined), ('Apple Maps', Icons.near_me_outlined)])
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.screen),
              leading: Icon(app.$2, color: c.brandAccent),
              title: Text(app.$1),
              trailing: Icon(Icons.open_in_new, size: 18, color: c.textSecondary),
              onTap: () {
                Navigator.of(sheet).pop();
                _snack('Đang mở ${app.$1}… (mô phỏng)');
              },
            ),
          const SizedBox(height: Space.md),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.iconColor});
  final IconData icon;
  final String label;
  final Color iconColor;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.pill), border: Border.all(color: c.borderSubtle)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 5),
        Text(label, style: context.tt.labelMedium),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.trailing});
  final IconData icon;
  final String label, value;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, Space.sm, trailing == null ? Space.lg : Space.xs, Space.sm),
        child: Row(children: [
          Icon(icon, size: 20, color: c.brandAccent),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
              const SizedBox(height: 2),
              Text(value, style: context.tt.bodyLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
          ?trailing,
        ]),
      ),
    );
  }
}

/// Secondary / Ghost Button §4.10
class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.icon, required this.iconColor, required this.label, required this.onPressed});
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceElevated,
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.borderSubtle),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: iconColor),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
