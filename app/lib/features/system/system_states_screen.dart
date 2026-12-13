import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../passport/stamp_unlock.dart';

/// SCR-20 — Empty, Offline & Error states (màn demo).
class SystemStatesScreen extends ConsumerWidget {
  const SystemStatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Trạng thái hệ thống')),
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.xxxl),
            children: [
              Text('Màn demo để xem các trạng thái đặc biệt của ứng dụng.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),

              // ---------- Offline
              const _Title('Mất kết nối mạng'),
              _Card(
                child: MergeSemantics(
                  child: Row(children: [
                    Icon(offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined, color: c.textSecondary),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Giả lập Offline', style: context.tt.titleMedium),
                        Text(offline ? 'Đang bật — banner hiện ở đầu mọi tab.' : 'Đang tắt — ứng dụng trực tuyến.',
                            style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                      ]),
                    ),
                    Switch(value: offline, onChanged: (v) => ref.read(offlineProvider.notifier).set(v)),
                  ]),
                ),
              ),

              // ---------- Empty passport
              const _Title('Hộ chiếu trống (người dùng mới)'),
              _Card(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  const SizedBox(height: Space.xxl),
                  const _EmptyPassportArt(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.xxl, Space.xl, Space.xxl, Space.xxl),
                    child: Column(children: [
                      Text('Trang hộ chiếu này còn trống. Chuyến đi đầu tiên sẽ là gì?', textAlign: TextAlign.center, style: context.tt.titleMedium),
                      const SizedBox(height: Space.sm),
                      Text('Bật ghi hành trình — con dấu đầu tiên sẽ tự xuất hiện khi bạn đến một tỉnh mới.',
                          textAlign: TextAlign.center, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
                      const SizedBox(height: Space.xl),
                      FilledButton.icon(
                        onPressed: () => context.go('/map'),
                        icon: const Icon(Icons.route_outlined, size: 20),
                        label: const Text('Bắt đầu ghi hành trình'),
                      ),
                    ]),
                  ),
                ]),
              ),

              // ---------- GPS off
              const _Title('GPS bị hạn chế / tắt'),
              _Card(
                child: Row(children: [
                  Icon(Icons.location_disabled_outlined, color: c.textSecondary),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Text('Xem hộp thoại hướng dẫn khi quyền vị trí bị tắt hoặc chỉ "Khi dùng ứng dụng".',
                        style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
                  ),
                ]),
              ),
              const SizedBox(height: Space.md),
              OutlinedButton.icon(
                onPressed: () => _showGpsDialog(context, ref),
                icon: const Icon(Icons.gps_off, size: 20),
                label: const Text('Giả lập GPS bị tắt'),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Future<void> _showGpsDialog(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<String>(context: context, builder: (_) => const _GpsOffDialog());
    if (!context.mounted) return;
    if (choice == 'settings') {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Đang mở Cài đặt hệ thống… (giả lập)')));
    } else if (choice == 'manual') {
      final r = await showModalBottomSheet<({String slug, String name, String microcopy})>(
          context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _ManualCheckinSheet());
      if (r != null && context.mounted) await showStampUnlock(context, slug: r.slug, name: r.name, microcopy: r.microcopy);
    }
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xs, Space.xxl, Space.xs, Space.md),
        child: Semantics(header: true, child: Text(text, style: context.tt.headlineMedium)),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(Space.lg)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.borderSubtle)),
      child: child,
    );
  }
}

/// Trang giấy hộ chiếu chưa có dấu: 4 ô dấu nét đứt.
class _EmptyPassportArt extends StatelessWidget {
  const _EmptyPassportArt();
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: 'Trang hộ chiếu chưa có con dấu nào',
      child: ExcludeSemantics(
        child: Container(
          width: 180,
          height: 220,
          decoration: BoxDecoration(
            color: context.isDark ? c.surfaceElevated : StampaColors.paper,
            borderRadius: BorderRadius.circular(Radii.small),
            border: Border.all(color: c.borderSubtle, width: 1.5),
          ),
          padding: const EdgeInsets.all(Space.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('VISAS · THỊ THỰC', style: context.tt.labelSmall?.copyWith(color: c.textSecondary, letterSpacing: 1.2)),
            const SizedBox(height: Space.sm),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                physics: const NeverScrollableScrollPhysics(),
                children: [for (var i = 0; i < 4; i++) CustomPaint(painter: _DashedCirclePainter(c.unvisited))],
              ),
            ),
            Align(alignment: AlignmentDirectional.bottomEnd, child: Text('01', style: context.tt.labelSmall?.copyWith(color: c.textSecondary))),
          ]),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = Rect.fromCircle(center: s.center(Offset.zero), radius: s.shortestSide / 2 - 4);
    const n = 20;
    for (var i = 0; i < n; i += 1) {
      canvas.drawArc(rect, i * 6.2831853 / n, 6.2831853 / n * .55, false, p);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter o) => o.color != color;
}

// ---------------------------------------------------------------- GPS off

class _GpsOffDialog extends StatelessWidget {
  const _GpsOffDialog();

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xxl),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.surfaceElevated, shape: BoxShape.circle),
              child: Icon(Icons.location_off_outlined, color: c.brandAccent, size: 28),
            ),
          ),
          const SizedBox(height: Space.lg),
          Text('Stampa chưa thấy vị trí của bạn', textAlign: TextAlign.center, style: context.tt.headlineMedium),
          const SizedBox(height: Space.sm),
          Text('Để tự ghi hành trình và đóng dấu, hãy mở lại quyền vị trí trong 2 bước:',
              textAlign: TextAlign.center, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.xl),
          const _Step(n: 1, icon: Icons.settings_outlined, title: 'Mở Cài đặt › Stampa › Vị trí', body: 'Trên Android: Cài đặt › Ứng dụng › Stampa › Quyền › Vị trí.'),
          const SizedBox(height: Space.md),
          const _Step(n: 2, icon: Icons.my_location, title: 'Chọn "Luôn luôn" và bật "Vị trí chính xác"', body: 'Vùng quanh nhà vẫn được ẩn theo cài đặt của bạn.'),
          const SizedBox(height: Space.xl),
          FilledButton(onPressed: () => Navigator.of(context).pop('settings'), child: const Text('Mở Cài đặt')),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop('manual'),
            icon: const Icon(Icons.pin_drop_outlined, size: 20),
            label: const Text('Check-in thủ công'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.textSecondary, minimumSize: const Size(44, 44)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Để sau'),
          ),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.icon, required this.title, required this.body});
  final int n;
  final IconData icon;
  final String title, body;
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(Radii.tile)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: StampaColors.forestStamp, shape: BoxShape.circle),
            child: Text('$n', style: context.tt.labelMedium?.copyWith(color: const Color(0xFFF2F2EE), fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(icon, size: 16, color: c.brandAccent),
                const SizedBox(width: 6),
                Expanded(child: Text(title, style: context.tt.titleMedium?.copyWith(fontSize: 15))),
              ]),
              const SizedBox(height: 2),
              Text(body, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Check-in thủ công: chọn tỉnh → đóng dấu (method thủ công, mock).
class _ManualCheckinSheet extends ConsumerWidget {
  const _ManualCheckinSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.sc;
    final dests = ref.watch(destinationsProvider('VN'));
    final mine = ref.watch(myStampsProvider).value ?? const [];
    final have = {for (final s in mine) s.slug};
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .6,
      maxChildSize: .9,
      builder: (context, ctrl) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Check-in thủ công', style: context.tt.headlineMedium),
            const SizedBox(height: Space.xs),
            Text('Chọn tỉnh bạn đang ở. Con dấu thủ công vẫn được ghi nhận vào hộ chiếu.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
          ]),
        ),
        Expanded(
          child: AsyncView(
            skeleton: const SkeletonList(count: 6),
            dests,
            builder: (list) => ListView.separated(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxl),
              itemCount: list.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: c.borderSubtle),
              itemBuilder: (context, i) {
                final d = list[i];
                final done = have.contains(d.slug);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 56,
                  leading: Icon(done ? Icons.check_circle : Icons.place_outlined, color: done ? c.brandAccent : c.textSecondary),
                  title: Text(d.name, style: context.tt.titleMedium),
                  subtitle: Text(done ? 'Đã có dấu · ${d.landmarkVi}' : d.landmarkVi, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                  onTap: () async {
                    final r = await ref.read(myStampsProvider.notifier).claim(d.slug, d.name);
                    if (context.mounted) Navigator.of(context).pop((slug: d.slug, name: d.name, microcopy: r.microcopy));
                  },
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}
