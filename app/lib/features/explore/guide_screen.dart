import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/skeleton.dart';

/// SCR-13 — Thông tin Tỉnh & Lịch trình Gợi ý.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  static const _keys = ['2d', '3-4d', '5d+'];
  static const _labels = ['2 ngày', '3–4 ngày', '5+ ngày'];
  String _duration = '2d';

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final page = ref.watch(destinationPageProvider(widget.slug));
    final name = page.value?.name;
    final hasContent = page.value?.placeIds.isNotEmpty ?? false;
    return Scaffold(
      backgroundColor: c.canvas,
      appBar: AppBar(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        title: Text(name == null ? 'Cẩm nang' : 'Cẩm nang $name'),
      ),
      body: page.isLoading
          ? const SkeletonPage(hero: false)
          : !hasContent
              ? const Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      title: 'Cẩm nang đang được biên soạn',
                      message: 'Lịch trình gợi ý & câu hỏi thường gặp cho nơi này sẽ sớm có mặt.',
                    ),
                  ),
                )
              : AsyncView(ref.watch(guideProvider(widget.slug)), skeleton: const SkeletonPage(hero: false), onRetry: () => ref.invalidate(guideProvider(widget.slug)), builder: (g) => _content(context, g)),
    );
  }

  Widget _content(BuildContext context, Guide g) {
    final c = context.sc;
    final days = g.durations[_duration] ?? const [];
    final total = days.fold<int>(0, (s, d) => s + d.distanceKm);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.xxxl * 2),
      children: [
        Text('Ở bao lâu?', style: context.tt.headlineMedium),
        const SizedBox(height: Space.md),
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: PillSegment<String>(
              values: _keys,
              labels: _labels,
              selected: _duration,
              onChanged: (v) => setState(() => _duration = v),
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        Row(children: [
          Icon(Icons.route_outlined, size: 18, color: c.textSecondary),
          const SizedBox(width: 6),
          Text('${days.length} ngày · ước tính ~$total km',
              style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: Space.lg),
        AnimatedSwitcher(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
          child: Column(
            key: ValueKey(_duration),
            children: [
              for (final d in days) ...[
                _DayCard(day: d.day, distanceKm: d.distanceKm, slots: d.slots),
                const SizedBox(height: Space.md),
              ],
              if (days.isEmpty) Text('Chưa có lịch trình cho lựa chọn này.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        const SizedBox(height: Space.xxl),
        Text('Câu hỏi thường gặp', style: context.tt.headlineMedium),
        const SizedBox(height: Space.md),
        for (final f in g.faq.take(5)) ...[
          _FaqTile(question: f.question, answer: f.answer),
          const SizedBox(height: Space.sm),
        ],
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.distanceKm, required this.slots});
  final int day, distanceKm;
  final List<({String part, List<String> items})> slots;

  static (String, IconData) _part(String p) => switch (p) {
        'morning' => ('Sáng', Icons.wb_sunny_outlined),
        'afternoon' => ('Chiều', Icons.wb_twilight_outlined),
        'evening' => ('Tối', Icons.nights_stay_outlined),
        _ => (p, Icons.schedule),
      };

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: c.borderSubtle)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: StampaColors.forestStamp, borderRadius: BorderRadius.circular(Radii.pill)),
            child: Text('Ngày $day', style: context.tt.labelMedium?.copyWith(color: const Color(0xFFF2F2EE), fontWeight: FontWeight.w600)),
          ),
          const Spacer(),
          Icon(Icons.two_wheeler_outlined, size: 16, color: c.textSecondary),
          const SizedBox(width: 4),
          Text('~$distanceKm km',
              style: context.tt.labelMedium?.copyWith(color: c.brandAccent, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: Space.md),
        for (var i = 0; i < slots.length; i++)
          Builder(builder: (context) {
            final (label, icon) = _part(slots[i].part);
            return IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Column(children: [
                  Icon(icon, size: 20, color: c.brandAccent),
                  if (i < slots.length - 1)
                    Expanded(child: Container(width: 1.5, margin: const EdgeInsets.symmetric(vertical: 4), color: c.borderSubtle)),
                ]),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < slots.length - 1 ? Space.md : 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(label, style: context.tt.labelMedium?.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      for (final it in slots[i].items) Text(it, style: context.tt.bodyLarge),
                    ]),
                  ),
                ),
              ]),
            );
          }),
      ]),
    );
  }
}

/// FAQ Accordion §4.9 — mũi tên xoay 180° trong 200 ms.
class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});
  final String question, answer;
  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final dur = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200);
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.tile), side: BorderSide(color: c.borderSubtle)),
      child: Semantics(
        expanded: _open,
        button: true,
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(widget.question, style: context.tt.titleMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w600))),
                AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: dur,
                  curve: Curves.easeOut,
                  child: Icon(Icons.keyboard_arrow_down, color: c.textSecondary),
                ),
              ]),
              AnimatedSize(
                duration: dur,
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: _open
                    ? Padding(
                        padding: const EdgeInsets.only(top: Space.sm),
                        child: Text(widget.answer, style: context.tt.bodyLarge?.copyWith(fontSize: 15, color: c.textSecondary)),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
