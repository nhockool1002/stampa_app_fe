import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'stamp_unlock.dart';

/// "Tôi đã từng đến đây" — đóng dấu cho nơi đã đi trước khi dùng Stampa, với ngày do người dùng chọn.
/// Tự ẩn khi tỉnh đã có dấu hoặc không có trong danh mục.
class PastVisitButton extends ConsumerWidget {
  const PastVisitButton({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dest = (ref.watch(destinationsProvider('VN')).value ?? const <Destination>[]).where((d) => d.slug == slug).firstOrNull;
    final stamps = ref.watch(myStampsProvider).value;
    if (dest == null || stamps == null || stamps.any((s) => s.slug == slug)) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () => claimPastVisit(context, ref, slug: slug, name: dest.name),
        icon: const Icon(Icons.history, size: 20),
        label: const Text('Tôi đã từng đến đây'),
      ),
    );
  }
}

Future<void> claimPastVisit(BuildContext context, WidgetRef ref, {required String slug, required String name}) async {
  final today = DateUtils.dateOnly(DateTime.now());
  final day = await showDatePicker(
    context: context,
    firstDate: DateTime(1950),
    lastDate: today,
    initialDatePickerMode: DatePickerMode.year,
    helpText: 'Bạn đến $name khi nào?',
    confirmText: 'Tiếp tục',
  );
  if (day == null || !context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Đóng dấu $name?'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Ngày trên con dấu: ${dmy(day)}. Không nhớ rõ thì ngày gần đúng cũng được.'),
        const SizedBox(height: Space.sm),
        Text('Dấu được ghi là "Đóng dấu thủ công". Hiện chưa đổi được ngày sau khi đóng.', style: ctx.tt.bodySmall?.copyWith(color: ctx.sc.textSecondary)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Huỷ')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đóng dấu')),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final r = await ref.read(myStampsProvider.notifier).claim(slug, name, visitedOn: day);
  if (context.mounted) await showStampUnlock(context, slug: slug, name: name, microcopy: r.microcopy);
}
