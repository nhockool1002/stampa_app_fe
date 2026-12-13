import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/api/api_client.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stamp_view.dart';

/// SCR-19 — Gói Stampa Pro (Paywall Freemium).
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  /// GET_MY_SUBSCRIPTION — kiểm tra gói Pro đã gắn với tài khoản (VERIFY_PURCHASE với store chưa có trên backend).
  Future<void> _restore() async {
    if (!ref.read(useApiProvider)) return _snack('Không tìm thấy giao dịch trước đó cho tài khoản này (giả lập).');
    try {
      final d = await ref.read(repoProvider).send('GET_MY_SUBSCRIPTION') as Map;
      final sub = d['subscription'] as Map? ?? const {};
      _snack(d['is_pro'] == true
          ? 'Đã khôi phục Stampa Pro (${sub['plan'] ?? 'gói'} · ${sub['status']}).'
          : 'Không tìm thấy gói Pro nào trên tài khoản này.');
    } catch (e) {
      _snack(e is ApiException ? e.message : 'Chưa kiểm tra được. Thử lại sau.');
    }
  }

  String _plan = 'yearly';

  void _close() => context.canPop() ? context.pop() : context.go('/passport');

  void _snack(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final data = ref.watch(proPlansProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.all(Space.sm),
              child: IconButton(
                tooltip: 'Đóng',
                style: IconButton.styleFrom(backgroundColor: c.surfaceElevated, minimumSize: const Size(44, 44)),
                onPressed: _close,
                icon: Icon(Icons.close, color: c.textPrimary),
              ),
            ),
          ),
          Expanded(
            child: AsyncView(
              skeleton: const SkeletonList(count: 5),
              data,
              builder: (d) {
                final plans = d.plans;
                final sel = plans.firstWhere((p) => p.plan == _plan, orElse: () => plans.first);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxl),
                  children: [
                    const _Hero(),
                    const SizedBox(height: Space.xl),
                    Semantics(header: true, child: Text(d.headline, textAlign: TextAlign.center, style: context.tt.headlineLarge)),
                    const SizedBox(height: Space.sm),
                    Text('Ghi hành trình và đóng dấu luôn miễn phí. Pro dành cho những chuyến đi xa hơn.',
                        textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: c.textSecondary)),
                    const SizedBox(height: Space.xxl),
                    _CompareTable(rows: d.compare),
                    const SizedBox(height: Space.xxl),
                    _PlanPicker(plans: plans, selected: sel.plan, onChanged: (p) => setState(() => _plan = p)),
                    const SizedBox(height: Space.xl),
                    FilledButton(
                      onPressed: () {
                        _snack('Đã bắt đầu dùng thử ${sel.trialDays} ngày Stampa Pro (giả lập).');
                        _close();
                      },
                      child: Text('Dùng thử ${sel.trialDays} ngày miễn phí'),
                    ),
                    const SizedBox(height: Space.sm),
                    Text('Sau đó ${sel.price}${sel.per}. Huỷ bất cứ lúc nào trước khi hết hạn dùng thử.',
                        textAlign: TextAlign.center, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                    const SizedBox(height: Space.sm),
                    Center(
                      child: TextButton(
                        style: TextButton.styleFrom(foregroundColor: c.brandAccent, minimumSize: const Size(44, 44)),
                        onPressed: _restore,
                        child: const Text('Khôi phục giao dịch'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

/// Minh hoạ: các con dấu đặc biệt xếp chồng.
class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      label: 'Minh hoạ con dấu trong cuốn hộ chiếu',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 150,
          child: Stack(alignment: Alignment.center, children: [
            Container(
              width: 220,
              height: 140,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(Radii.tile),
                border: Border.all(color: c.borderSubtle),
              ),
            ),
            Transform.translate(
              offset: const Offset(-48, 4),
              child: Transform.rotate(angle: -.16, child: StampView(country: 'VN', slug: 'lam-dong', frame: 'O', date: DateTime(2026, 2, 17), size: 104)),
            ),
            Transform.translate(
              offset: const Offset(50, -6),
              child: Transform.rotate(angle: .12, child: StampView(country: 'VN', slug: '_country', date: DateTime(2026, 2, 17), size: 96)),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: StampaColors.forestStamp, borderRadius: BorderRadius.circular(Radii.pill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.workspace_premium_outlined, size: 14, color: StampaColors.mintTrail),
                  const SizedBox(width: 4),
                  Text('STAMPA PRO', style: context.tt.labelSmall?.copyWith(color: StampaColors.mintTrail, letterSpacing: 1)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CompareTable extends StatelessWidget {
  const _CompareTable({required this.rows});
  final List<List<String>> rows;

  Widget _cell(BuildContext context, String v, {required bool pro}) {
    final c = context.sc;
    if (v == '✓') {
      return Semantics(label: 'Có', child: Icon(Icons.check_circle, size: 22, color: c.brandAccent));
    }
    if (v == '—') {
      return Semantics(label: 'Không có', child: Icon(Icons.remove, size: 20, color: c.textSecondary));
    }
    return Text(v,
        textAlign: TextAlign.center,
        style: context.tt.labelMedium?.copyWith(color: pro ? c.textPrimary : c.textSecondary, fontWeight: pro ? FontWeight.w700 : FontWeight.w500));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.borderSubtle)),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(2.2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1.1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
            children: [
              Padding(padding: const EdgeInsets.all(Space.lg), child: Text('Tính năng', style: context.tt.labelMedium?.copyWith(color: c.textSecondary))),
              Text('Miễn phí', textAlign: TextAlign.center, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
              Container(
                height: 52,
                alignment: Alignment.center,
                color: c.brandAccent.withValues(alpha: .10),
                child: Text('Pro', style: context.tt.titleMedium?.copyWith(color: c.brandAccent)),
              ),
            ],
          ),
          for (var i = 0; i < rows.length; i++)
            TableRow(
              decoration: i == rows.length - 1 ? null : BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                  child: Text(rows[i][0], style: context.tt.bodyMedium),
                ),
                Padding(padding: const EdgeInsets.all(Space.xs), child: Center(child: _cell(context, rows[i][1], pro: false))),
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  color: c.brandAccent.withValues(alpha: .10),
                  padding: const EdgeInsets.all(Space.xs),
                  child: _cell(context, rows[i][2], pro: true),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PlanPicker extends StatelessWidget {
  const _PlanPicker({required this.plans, required this.selected, required this.onChanged});
  final List<ProPlan> plans;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final cards = [for (final p in plans) _PlanCard(plan: p, selected: p.plan == selected, onTap: () => onChanged(p.plan))];
    // Chữ phóng lớn → xếp 1 cột.
    final big = MediaQuery.textScalerOf(context).scale(16) > 22;
    if (big) {
      return Column(children: [for (final w in cards) Padding(padding: const EdgeInsets.only(bottom: Space.md), child: w)]);
    }
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: Space.md),
          Expanded(child: cards[i]),
        ],
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.selected, required this.onTap});
  final ProPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Gói ${plan.label}, ${plan.price}${plan.per}${plan.badge != null ? ', ${plan.badge}' : ''}',
      child: ExcludeSemantics(
        child: Material(
          color: selected ? c.surfaceElevated : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.tile),
            side: BorderSide(color: selected ? c.brandAccent : c.borderSubtle, width: selected ? 2 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.tile),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 22, color: selected ? c.brandAccent : c.textSecondary),
                  const Spacer(),
                  if (plan.badge != null)
                    Flexible(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: StampaColors.mintTrail, borderRadius: BorderRadius.circular(Radii.pill)),
                        child: Text(plan.badge!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.labelSmall?.copyWith(color: StampaColors.forestStamp, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ]),
                const SizedBox(height: Space.md),
                Text(plan.label, style: context.tt.titleMedium),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: plan.price, style: context.tt.headlineMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                    TextSpan(text: plan.per, style: context.tt.labelMedium?.copyWith(color: c.textSecondary)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
